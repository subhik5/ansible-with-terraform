#key pair we add key-pair in this =
resource "aws_key_pair" "my_key" {
    key_name = "ansible-terra-key"
    public_key = file("ansible-terra-key.pub")
}

#vpc & security group
resource aws_default_vpc default {
}

# security group 
resource aws_security_group my_security_group {
    name = "automate-sg"
    description = "this will add a TF generated security group"
    vpc_id = aws_default_vpc.default.id #interpolation 

# inbound rules
ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "open 22 port"

}

ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "http open"
}

# outbound rules
egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "allow all"
}
    tags = {
        Name = "automate=sg"
    }
}

#ec2 instance using all resources

resource "aws_instance" "my_instance" {
    for_each = tomap({
        master_server = "ami-0ec10929233384c7f"  #ubuntu
        server_1 = "ami-0ec10929233384c7f"       #ubuntu
        server_2 =  "ami-056244ee7f6e2feb8"      #red-hat
        server_3 = "ami-02dfbd4ff395f2a1b"      #linux
    })

    depends_on = [ aws_security_group.my_security_group, aws_key_pair.my_key ]
    key_name = aws_key_pair.my_key.key_name  #interpolation
    security_groups = [aws_security_group.my_security_group.name]
    instance_type = "t2.micro"              #var.ec2_instance_type
    ami = each.value  #ubuntu
    

    root_block_device {
        volume_size = 10
        volume_type = "gp3"
    }
    tags = {
      Name = each.key                 #Name = "ec2-automate"
    }
}
