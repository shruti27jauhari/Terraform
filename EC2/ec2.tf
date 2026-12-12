# keypair

resource "aws_key_pair" "my_key" {
    key_name = "my-key"
    public_key = file("my-key.pub")
}

#vpc

resource "aws_default_vpc" "default" {
    tags = {
        Name = "default_vpc"
    }
}

#security group

resource "aws_security_group" "my_security_group" {
    name        = "my-security-group"
    description = "My security group"
    vpc_id      = aws_default_vpc.default.id
    ingress {
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow SSH access"
    }
    ingress {
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow HTTP access"
    }
    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow all outbound traffic"
    }
    tags = {
        Name = "my-security-group"
    }
}

#ec2 instance
resource "aws_instance" "my_instance" {
    for_each = tomap({
        shruti = "t2.micro"
        loukik = "t2.medium"
        ankit = "t2.micro"
    })
    key_name = aws_key_pair.my_key.key_name
    vpc_security_group_ids = [aws_security_group.my_security_group.id]
    ami = var.instance_ami
    user_data = file("nginxinstallation.sh")
    instance_type = each.value
    root_block_device {
        volume_size = var.volume_size
        volume_type = var.volume_type
        tags = {
            Name = "EBS-volume"
        }
    }
    tags = {
        Name = each.key    }
}

