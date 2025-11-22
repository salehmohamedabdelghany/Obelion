resource "aws_vpc" "Virtual_private_cloud" {
    cidr_block = ["10.46.0.0/16"]
    enable_dns_support = true
    enable_dns_hostnames = true


}

resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.Virtual_private_cloud.id
}

resource "aws_subnet" "public" {
    vpc_id = aws_vpc.Virtual_private_cloud.id
    cidr_block = "10.46.1.0/24"
    map_public_ip_on_launch = true
    availability_zone = "us-east-1a"
}

resource "aws_subnet" "private_1" {
    vpc_id = aws_vpc.Virtual_private_cloud.id
    cidr_block = "10.46.2.0/24"
    map_public_ip_on_launch = false
    availability_zone = "us-east-1b"
}

resource "aws_subnet" "private_2" {
    vpc_id = aws_vpc.Virtual_private_cloud.id
    cidr_block = "10.46.3.0/24"
    map_public_ip_on_launch = false
    availability_zone = "us-east-1c"
}

resource "aws_nat_gateway" "nat" {
    allocation_id = aws_eip.nat.id
    subnet_id = aws_subnet.public.id
}

resource "aws_eip" "nat" {
    vpc = true
}

resource "aws_route_table" "public" {
    vpc_id = aws_vpc.Virtual_private_cloud.id
}

resource "aws_route_table" "private" {
    vpc_id = aws_vpc.Virtual_private_cloud.id
}

resource "aws_route" "public" {
    route_table_id = aws_route_table.public.id
    destination_cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
}

resource "aws_route" "private" {
    route_table_id = aws_route_table.private.id
    destination_cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
}
#### Route table association public and private (assign route table to subnet)
resource "aws_route_table_association" "public" {
    subnet_id = aws_subnet.public.id
    route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
    subnet_id = aws_subnet.private.id
    route_table_id = aws_route_table.private.id
}

resource "aws_security_group" "forntend" {
    name = "frontend"
    description = "Security group"
    vpc_id = aws_vpc.Virtual_private_cloud.id

    ingress {
        from_port = 22   ##### SSH
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    ingress {
        from_port = 80    ##### HTTP browser
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    ingress {
        from_port = 443
        to_port = 443
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
} 

resource "aws_security_group" "backend" {
    name = "backend"
    description = "Security group for backend"
    vpc_id = aws_vpc.Virtual_private_cloud.id

    ingress {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    ingress {
        from_port = 8000
        to_port = 8000
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
}
