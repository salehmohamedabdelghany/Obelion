
resource "aws_security_group" "rds_sg" {
  name        = "rds-sqlserver-sg"
  description = "Allow inbound traffic to SQL Server RDS instance"
  vpc_id      = aws_vpc.main.id # Assumes aws_vpc.main is defined in network.tf

  ingress {
    from_port       = 1433
    to_port         = 1433
    protocol        = "tcp"
    security_groups = [aws_security_group.app_instance_sg.id] # Allow traffic from application instances
    description     = "Allow SQL Server traffic from application instances"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "rds-sqlserver-sg"
  }
}

resource "aws_security_group" "app_instance_sg" {
  name        = "app-instance-sg"
  description = "Security group for application instances connecting to RDS"
  vpc_id      = aws_vpc.main.id # Assumes aws_vpc.main is defined in network.tf

  egress {
    from_port       = 1433
    to_port         = 1433
    protocol        = "tcp"
    security_groups = [aws_security_group.rds_sg.id] # Allow outbound to RDS
    description     = "Allow outbound SQL Server traffic to RDS"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "app-instance-sg"
  }
}

resource "aws_db_subnet_group" "private_rds_subnet_group" {
  name        = "private-rds-subnet-group"
  description = "Private subnet group for RDS instance"
  subnet_ids  = [aws_subnet.private_subnet_a.id, aws_subnet.private_subnet_b.id] # Assumes private_subnet_a and private_subnet_b are defined in network.tf

  tags = {
    Name = "private-rds-subnet-group"
  }
}

resource "aws_db_instance" "sqlserver_db" {
  allocated_storage    = 20
  engine               = "sqlserver-se" # SQL Server Standard Edition
  engine_version       = "15.00.4261.1" # Example version, choose a supported one
  instance_class       = "db.t3.medium"
  db_name              = "mydatabase"
  username             = "admin"
  password             = "YourStrongPassword123!" # Replace with a strong password or use secrets manager
  port                 = 1433
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name = aws_db_subnet_group.private_rds_subnet_group.name
  publicly_accessible  = false
  skip_final_snapshot  = true # Set to false for production environments
  multi_az             = false # Set to true for high availability
  storage_type         = "gp2"
  identifier           = "my-sqlserver-instance"

  tags = {
    Name = "my-sqlserver-instance"
  }
}
