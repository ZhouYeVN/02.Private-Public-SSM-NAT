
resource "aws_security_group" "server_a" {
  name        = "${var.project_prefix}-sg-a"
  description = "Security group for server A"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH access for server A"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  revoke_rules_on_delete = true

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-sg-a" }
  )
}

resource "aws_security_group" "server_b" {
  name        = "${var.project_prefix}-sg-b"
  description = "Security group for server B"
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  revoke_rules_on_delete = true

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-sg-b" }
  )
}

resource "aws_security_group" "server_c" {
  name        = "${var.project_prefix}-sg-c"
  description = "Security group for server C"
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  revoke_rules_on_delete = true

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-sg-c" }
  )
}

resource "aws_security_group" "server_d" {
  name        = "${var.project_prefix}-sg-d"
  description = "Security group for server D"
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  revoke_rules_on_delete = true

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-sg-d" }
  )
}