resource "aws_vpc" "my-custom-vpc" {
    cidr_block = var.cidr
}

resource "aws_subnet" "public-subnet-1a" {
    vpc_id = aws_vpc.my-custom-vpc.id
    cidr_block = "10.0.0.0/18"
    availability_zone = "us-east-1a"
    map_public_ip_on_launch = true
}

resource "aws_subnet" "public-subnet-1b" {
    vpc_id = aws_vpc.my-custom-vpc.id
    cidr_block = "10.0.64.0/18"
    availability_zone = "us-east-1b"
    map_public_ip_on_launch = true
}

resource "aws_subnet" "private-subnet-1a" {
    vpc_id = aws_vpc.my-custom-vpc.id
    cidr_block = "10.0.128.0/18"
    availability_zone = "us-east-1a"
}

resource "aws_subnet" "private-subnet-1b" {
    vpc_id = aws_vpc.my-custom-vpc.id
    cidr_block = "10.0.192.0/19"
    availability_zone = "us-east-1b"
}

resource "aws_subnet" "database-subnet-1a" {
    vpc_id = aws_vpc.my-custom-vpc.id
    cidr_block = "10.0.224.0/20"
    availability_zone = "us-east-1a"
}

resource "aws_subnet" "database-subnet-1b" {
    vpc_id = aws_vpc.my-custom-vpc.id
    cidr_block = "10.0.240.0/20"
    availability_zone = "us-east-1b"
}

resource "aws_internet_gateway" "my-custom-vpc_igw" {
    vpc_id = aws_vpc.my-custom-vpc.id
}

resource "aws_route_table" "my-custom-vpc-public-rt" {
    vpc_id = aws_vpc.my-custom-vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.my-custom-vpc_igw.id
    }
}

resource "aws_route_table_association" "public-subnet-association" {
    subnet_id = aws_subnet.public-subnet-1a.id
    route_table_id = aws_route_table.my-custom-vpc-public-rt.id
}

resource "aws_route_table_association" "public-subnet-association-1b" {
    subnet_id = aws_subnet.public-subnet-1b.id
    route_table_id = aws_route_table.my-custom-vpc-public-rt.id
}

resource "aws_eip" "nat-gateway-1a-eip" {
    domain = "vpc"
}

resource "aws_eip" "nat-gateway-1b-eip" {
    domain = "vpc"
}

resource "aws_nat_gateway" "nat-gateway-1a" {
    allocation_id = aws_eip.nat-gateway-1a-eip.id
    subnet_id = aws_subnet.public-subnet-1a.id
}

resource "aws_nat_gateway" "nat-gateway-1b" {
    allocation_id = aws_eip.nat-gateway-1b-eip.id
    subnet_id = aws_subnet.public-subnet-1b.id
}

resource "aws_route_table" "private-route-table-1a" {
    vpc_id = aws_vpc.my-custom-vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.nat-gateway-1a.id
    }
}

resource "aws_route_table" "private-route-table-1b" {
    vpc_id = aws_vpc.my-custom-vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.nat-gateway-1b.id
    }
}

resource "aws_route_table_association" "private-subnet-association-1a" {
    route_table_id = aws_route_table.private-route-table-1a.id
    subnet_id = aws_subnet.private-subnet-1a.id
}

resource "aws_route_table_association" "private-subnet-association-1b" {
    route_table_id = aws_route_table.private-route-table-1b.id
    subnet_id = aws_subnet.private-subnet-1b.id
}

resource "aws_route_table" "database-route-table-1a" {
    vpc_id = aws_vpc.my-custom-vpc.id
}

resource "aws_route_table" "database-route-table-1b" {
    vpc_id = aws_vpc.my-custom-vpc.id
}

resource "aws_route_table_association" "database-subnet-association-1a" {
    route_table_id = aws_route_table.database-route-table-1a.id
    subnet_id = aws_subnet.database-subnet-1a.id
}

resource "aws_route_table_association" "database-subnet-association-1b" {
    route_table_id = aws_route_table.database-route-table-1b.id
    subnet_id = aws_subnet.database-subnet-1b.id
}

resource "aws_security_group" "lb-sg" {
    name = "lb-sg"
    vpc_id = aws_vpc.my-custom-vpc.id

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}

resource "aws_security_group" "ec2-sg" {
    name = "ec2-sg"
    vpc_id = aws_vpc.my-custom-vpc.id
    
    ingress {
        from_port = 8080
        to_port = 8080
        protocol = "tcp"
        security_groups = [aws_security_group.lb-sg.id]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}

resource "aws_security_group" "database-sg" {
    name = "database-sg"
    vpc_id = aws_vpc.my-custom-vpc.id

    ingress {
        from_port = 3306
        to_port = 3306
        protocol = "tcp"
        security_groups = [aws_security_group.ec2-sg.id]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}


resource "aws_db_subnet_group" "database-subnet-group" {
    name = "database-subnet-group"

    subnet_ids = [
        aws_subnet.database-subnet-1a.id,
        aws_subnet.database-subnet-1b.id
    ]
}

resource "aws_db_instance" "database-1a" {
    allocated_storage = 10
    db_name = "database-1a"
    engine = "mysql"
    engine_version = "8.4.13"
    instance_class = "db.t3.micro"
    username = "admin"
    password = "admin"
    vpc_security_group_ids = [aws_security_group.database-sg.id]
    db_subnet_group_name = aws_db_subnet_group.database-subnet-group.name
    publicly_accessible = false
    availability_zone = "us-east-1a"
}

resource "aws_db_instance" "database-1b" {
    allocated_storage = 10
    db_name = "database-1b"
    engine = "mysql"
    engine_version = "8.4.13"
    instance_class = "db.t3.micro"
    username = "admin"
    password = "admin"
    vpc_security_group_ids = [aws_security_group.database-sg.id]
    db_subnet_group_name = aws_db_subnet_group.database-subnet-group.name
    publicly_accessible = false
    availability_zone = "us-east-1b"
}

resource "aws_lb_target_group" "ec2-target-group" {
    name = "ec2-target-group"
    port = 8080
    protocol = "HTTP"
    vpc_id = aws_vpc.my-custom-vpc.id
    target_type = "instance"

    health_check {
        enabled = true
        interval = 30
        path = "/"
        timeout = 5
        healthy_threshold = 2
        unhealthy_threshold = 2
    }
}


resource "aws_lb" "ec2-load-balancer" {
    name = "ec2-load-balancer"
    internal = false
    load_balancer_type = "application"

    security_groups = [aws_security_group.lb-sg.id]

    subnets = [
        aws_subnet.public-subnet-1a.id,
        aws_subnet.public-subnet-1b.id
    ]
}

resource "aws_lb_listener" "http-listener" {
    load_balancer_arn = aws_lb.ec2-load-balancer.arn
    port = 80
    protocol = "HTTP"

    default_action {
        type = "forward"
        target_group_arn = aws_lb_target_group.ec2-target-group.arn
    }
}

resource "aws_launch_template" "ec2-template" {
    name_prefix   = "ec2-template-"
    image_id      = "ami-03bb220679d2049ac"
    instance_type = "t3.micro"

    vpc_security_group_ids = [
        aws_security_group.ec2-sg.id
    ]
}

resource "aws_autoscaling_group" "ec2_asg" {
    name                = "ec2-asg"

    min_size            = 2
    max_size            = 4
    desired_capacity    = 2

    vpc_zone_identifier = [
        aws_subnet.private-subnet-1a.id,
        aws_subnet.private-subnet-1b.id
    ]

    launch_template {
        id      = aws_launch_template.ec2-template.id
        version = "$Latest"
    }

    target_group_arns = [
        aws_lb_target_group.ec2-target-group.arn
    ]

    health_check_type         = "ELB"
    health_check_grace_period = 300
}