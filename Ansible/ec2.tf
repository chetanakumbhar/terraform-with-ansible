resource "aws_key_pair" "my_key_pair" {
  key_name   = "terra-key-ansible"
  public_key = file("${path.module}/terra-key-ansible.pem.pub")
}

#Vpc and security
data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "my_security_group" {
  name        = "allow_ssh"
  description = "Allow SSH inbound traffic"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow SSH from anywhere"
  }

  ingress {
    from_port = 80 
    to_port   = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTP from anywhere"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }
}

#EC2 instance
resource "aws_instance" "my_instance" {
    for_each = tomap({
        ansi_control = "ami-0e3c0368ae603fc18" # Ubuntu
        ansi_1 = "ami-0e3c0368ae603fc18" # Ubuntu
        ansi_2 = "ami-0004c7e48ea91999c" # RedHat
    })
    key_name        = aws_key_pair.my_key_pair.key_name
    security_groups = [aws_security_group.my_security_group.name]
    instance_type   = "t2.micro"
    ami             = each.value
    root_block_device {
        volume_size = 10
        volume_type = "gp3"
    }
    tags = {
        Name = each.key
    }
}