resource "aws_vpc" "shopnow_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.shopnow_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name                                      = "${var.project_name}-public-subnet"
    "kubernetes.io/cluster/seema-shopnow-eks" = "shared"
    "kubernetes.io/role/elb"                  = "1"
  }
}

resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.shopnow_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.aws_region}a"

  tags = {
    Name                                      = "${var.project_name}-private-subnet"
    "kubernetes.io/cluster/seema-shopnow-eks" = "shared"
    "kubernetes.io/role/internal-elb"         = "1"
  }
}

resource "aws_internet_gateway" "shopnow_igw" {
  vpc_id = aws_vpc.shopnow_vpc.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.shopnow_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.shopnow_igw.id
  }

  #route {
  #  cidr_block                = "172.31.4.78/32"
  #  vpc_peering_connection_id = "pcx-064c00051b4190a34"
  #}

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "public_rta" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.shopnow_vpc.id
  cidr_block              = "10.0.3.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true

  tags = {
    Name                                      = "${var.project_name}-public-subnet-2"
    "kubernetes.io/cluster/seema-shopnow-eks" = "shared"
    "kubernetes.io/role/elb"                  = "1"
  }
}

resource "aws_subnet" "private_subnet_2" {
  vpc_id            = aws_vpc.shopnow_vpc.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "${var.aws_region}b"

  tags = {
    Name                                      = "${var.project_name}-private-subnet-2"
    "kubernetes.io/cluster/seema-shopnow-eks" = "shared"
    "kubernetes.io/role/internal-elb"         = "1"
  }
}

resource "aws_route_table_association" "public_rta_2" {
  subnet_id      = aws_subnet.public_subnet_2.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_ec2_tag" "public_subnet_eks" {
  resource_id = aws_subnet.public_subnet.id
  key         = "kubernetes.io/cluster/${var.project_name}-eks"
  value       = "shared"
}

resource "aws_ec2_tag" "public_subnet_2_eks" {
  resource_id = aws_subnet.public_subnet_2.id
  key         = "kubernetes.io/cluster/${var.project_name}-eks"
  value       = "shared"
}

resource "aws_ec2_tag" "private_subnet_eks" {
  resource_id = aws_subnet.private_subnet.id
  key         = "kubernetes.io/cluster/${var.project_name}-eks"
  value       = "shared"
}

resource "aws_ec2_tag" "private_subnet_2_eks" {
  resource_id = aws_subnet.private_subnet_2.id
  key         = "kubernetes.io/cluster/${var.project_name}-eks"
  value       = "shared"
}

resource "aws_ec2_tag" "public_elb_tag" {
  resource_id = aws_subnet.public_subnet.id
  key         = "kubernetes.io/role/elb"
  value       = "1"
}

resource "aws_ec2_tag" "public_elb_tag_2" {
  resource_id = aws_subnet.public_subnet_2.id
  key         = "kubernetes.io/role/elb"
  value       = "1"
}

resource "aws_ec2_tag" "private_elb_tag" {
  resource_id = aws_subnet.private_subnet.id
  key         = "kubernetes.io/role/internal-elb"
  value       = "1"
}

resource "aws_ec2_tag" "private_elb_tag_2" {
  resource_id = aws_subnet.private_subnet_2.id
  key         = "kubernetes.io/role/internal-elb"
  value       = "1"
}