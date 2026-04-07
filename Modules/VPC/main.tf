resource "aws_vpc" "main" {
    cidr_block      = var.vpc_cidr_block
    tags = merge(
        local.common_tags,
        {
            "Name"  = "${var.org_name}-${var.env}-vpc"
        }
    )
}

resource "aws_subnet" "public" {
    depends_on = [aws_vpc.main]
    count               = length(var.public_subnet_cidr)
    vpc_id              = aws_vpc.main.id
    availability_zone   = element(var.availability_zone, count.index)
    cidr_block          = element(var.public_subnet_cidr, count.index)

    tags                = merge(
        local.common_tags,
        {
            "Name"      = "${var.org_name}-${var.env}-public-subnet-${element(var.availability_zone, count.index)}"
            "kubernetes.io/role/elb" = "1"
            "kubernetes.io/cluster/techvk-prod-eks" = "shared"
        }
    )
}

resource "aws_subnet" "private" {
    count               = length(var.private_subnet_cidr)
    vpc_id              = aws_vpc.main.id
    availability_zone   = element(var.availability_zone, count.index)
    cidr_block          = element(var.private_subnet_cidr, count.index)

    tags                = merge(
        local.common_tags,
        {
            "Name"      = "${var.org_name}-${var.env}-private-subnet-${element(var.availability_zone, count.index)}"
            "kubernetes.io/role/internal-elb"           = "1"
            "kubernetes.io/role/elb" = "1"
            "kubernetes.io/cluster/techvk-prod-eks" = "shared"
        }
    )
}

resource "aws_subnet" "database" {
    count               = length(var.database_subnet_cidr)
    vpc_id              = aws_vpc.main.id
    availability_zone   = element(var.availability_zone, count.index)
    cidr_block          = element(var.database_subnet_cidr, count.index)

    tags                = merge(
        local.common_tags,
        {
            "Name"      = "${var.org_name}-${var.env}-database-subnet-${element(var.availability_zone, count.index)}"
        }
    )
}

resource "aws_subnet" "node" {
    count               = length(var.node_subnet_cidr)
    vpc_id              = aws_vpc.main.id
    availability_zone   = element(var.availability_zone, count.index)
    cidr_block          = element(var.node_subnet_cidr, count.index)

    tags                = merge(
        local.common_tags,
        {
            "Name"      = "${var.org_name}-${var.env}-node-subnet-${element(var.availability_zone, count.index)}"
            "kubernetes.io/role/elb" = "1"
            "kubernetes.io/cluster/techvk-prod-eks" = "shared"
             "karpenter.sh/discovery" = "${var.org_name}-${var.env}-eks"
        }
    )
}

resource "aws_internet_gateway" "igw" {
  depends_on = [aws_vpc.main]
  vpc_id = aws_vpc.main.id
    tags = merge(
        local.common_tags,
        {
            "Name"  = "${var.org_name}-${var.env}-IGW"
        }
    )
}

resource "aws_eip" "nat_eip" {
  depends_on = [aws_internet_gateway.igw]
  tags = merge(
        local.common_tags,
        {
            "Name"  = "${var.org_name}-${var.env}-NAT-EIP"
        }
    )
}

resource "aws_nat_gateway" "nat" {
  depends_on = [aws_eip.nat_eip, aws_subnet.public]
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public[0].id
  tags          = merge(
        local.common_tags,
        {
         "Name" = "${var.org_name}-${var.env}-Nat"
        }
  )
}

resource "aws_route_table" "public-rt" {
    depends_on = [aws_internet_gateway.igw]
    vpc_id          = aws_vpc.main.id
    route {
     cidr_block  = "0.0.0.0/0"
     gateway_id  = aws_internet_gateway.igw.id
  }
    tags            = merge(
        local.common_tags,
        {
            "Name"  = "${var.org_name}-${var.env}-public-route-table"
        }
    )
}

resource "aws_route_table" "private-rt" {
  depends_on = [aws_nat_gateway.nat]
  vpc_id            = aws_vpc.main.id
  route {
   cidr_block       = "0.0.0.0/0"
   nat_gateway_id   = aws_nat_gateway.nat.id
  }
    tags            = merge(
        local.common_tags,
        {
            "Name"  = "${var.org_name}-${var.env}-private-route-table"
        }
    )
}

resource "aws_route_table" "database-rt" {
  vpc_id            = aws_vpc.main.id
  route {
   cidr_block       = "0.0.0.0/0"
   nat_gateway_id   = aws_nat_gateway.nat.id
  }
    tags            = merge(
        local.common_tags,
        {
            "Name"  = "${var.org_name}-${var.env}-database-route-table"
        }
    )
}

resource "aws_route_table" "node-rt" {
  vpc_id            = aws_vpc.main.id
  route {
   cidr_block       = "0.0.0.0/0"
   nat_gateway_id   = aws_nat_gateway.nat.id
  }
    tags            = merge(
        local.common_tags,
        {
            "Name"  = "${var.org_name}-${var.env}-node-route-table"
        }
    )
}

resource "aws_route_table_association" "public-rt-association" {
  count             = length(var.public_subnet_cidr)
  subnet_id         = element(aws_subnet.public.*.id, count.index)
  route_table_id    = aws_route_table.public-rt.id
}

resource "aws_route_table_association" "private-rt-association" {
  count             = length(var.private_subnet_cidr)
  subnet_id         = element(aws_subnet.private.*.id, count.index)
  route_table_id    = aws_route_table.private-rt.id
}

resource "aws_route_table_association" "database-rt-association" {
  count             = length(var.database_subnet_cidr)
  subnet_id         = element(aws_subnet.database.*.id, count.index)
  route_table_id    = aws_route_table.database-rt.id
}

resource "aws_route_table_association" "node-rt-association" {
  count             = length(var.node_subnet_cidr)
  subnet_id         = element(aws_subnet.node.*.id, count.index)
  route_table_id    = aws_route_table.node-rt.id
}


resource "aws_security_group" "pritunl_vpn_sg" {
  name               = "${var.org_name}-${var.env}-pritunl-sg"
  description        = "${var.org_name}-${var.env}-pritunl-sg"
  vpc_id             = aws_vpc.main.id
    ingress {
    description      = "https"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["183.82.250.99/32"]
    }
    ingress {
    description      = "pritunl-tcp"
    from_port        = 13905
    to_port          = 13905
    protocol         = "tcp"
    cidr_blocks      = ["183.82.250.99/32"]
    }
    ingress {
    description      = "pritunl-tcp"
    from_port        = 13905
    to_port          = 13905
    protocol         = "tcp"
    cidr_blocks      = ["49.47.216.217/32"]
    }
    ingress {
    description      = "Vikash"
    from_port        = 13905
    to_port          = 13905
    protocol         = "tcp"
    cidr_blocks      = ["136.232.0.0/16"]
    }    
    ingress {
    description      = "Vikash"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["136.232.0.0/16"]
    }   
    egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
  }

 tags = merge(
        local.common_tags,
    { 
        "Name" = "${var.org_name}-${var.env}-pritunl-sg"
    }
  )
}

resource "aws_network_acl" "public" {
  vpc_id = aws_vpc.main.id
  subnet_ids = aws_subnet.public[*].id

  # allow all traffic
  ingress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  # allow all outgoing traffic 
  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  tags = merge(
    local.common_tags,
    {
      "Name" = "${var.org_name}-${var.env}-public-nacl"
    }
  )
}

resource "aws_network_acl" "private" {
  vpc_id = aws_vpc.main.id
  subnet_ids = aws_subnet.private[*].id

  # We are allow inbound traffic
  ingress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = var.vpc_cidr_block
    from_port  = 0
    to_port    = 0
  }

  # allow ephemeral ports
  ingress {
    protocol   = "tcp"
    rule_no    = 110
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }

  # allow all outbound traffic
  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  tags = merge(
    local.common_tags,
    {
      "Name" = "${var.org_name}-${var.env}-private-nacl"
    }
  )
}

# Network ACL for Database Subnets
resource "aws_network_acl" "database" {
  vpc_id = aws_vpc.main.id
  subnet_ids = aws_subnet.database[*].id

  # Allow inbound traffic from VPC CIDR
  ingress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = var.vpc_cidr_block
    from_port  = 0
    to_port    = 0
  }

  # Allow MySQL inbound traffic from private subnets
  ingress {
    protocol   = "tcp"
    rule_no    = 110
    action     = "allow"
    cidr_block = var.vpc_cidr_block
    from_port  = 3306
    to_port    = 3306
  }

  # Allow all outbound traffic
  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  tags = merge(
    local.common_tags,
    {
      "Name" = "${var.org_name}-${var.env}-database-nacl"
    }
  )
}
