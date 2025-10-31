
resource "aws_security_group_rule" "a_to_c" {
  type                     = "ingress"
  description              = "Allow server A to initiate traffic to server C"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.server_c.id
  source_security_group_id = aws_security_group.server_a.id
}

resource "aws_security_group_rule" "b_to_c" {
  type                     = "ingress"
  description              = "Allow server B to initiate traffic to server C"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.server_c.id
  source_security_group_id = aws_security_group.server_b.id
}

resource "aws_security_group_rule" "c_to_b" {
  type                     = "ingress"
  description              = "Allow server C to initiate traffic to server B"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.server_b.id
  source_security_group_id = aws_security_group.server_c.id
}

resource "aws_security_group_rule" "d_to_c" {
  type                     = "ingress"
  description              = "Allow server D to initiate traffic to server C"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.server_c.id
  source_security_group_id = aws_security_group.server_d.id
}