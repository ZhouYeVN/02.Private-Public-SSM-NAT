data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  # Input (keep as locals or switch to a variable if you want it configurable)
  subnet_cidrs = {
    public_a  = "10.0.1.0/24"
    private_b = "10.0.2.0/24"
    private_c = "10.0.3.0/24"
    private_d = "10.0.4.0/24"
  }

  # Optional: explicit pretty names (fallback to key if missing)
  subnet_names = {
    public_a  = "Public-Subnet-A"
    private_b = "Private-Subnet-B"
    private_c = "Private-Subnet-C"
    private_d = "Private-Subnet-D"
  }

  # AZ helpers
  az_names = data.aws_availability_zones.available.names
  az_count = length(local.az_names)

  # Single source of truth for all subnet metadata (incl. AZ)
  subnets = {
    for idx, key in sort(keys(local.subnet_cidrs)) :
    key => {
      name   = try(local.subnet_names[key], key)
      cidr   = local.subnet_cidrs[key]
      public = startswith(key, "public_")           # true if key starts with "public_"
      az     = local.az_names[idx % local.az_count] # round-robin AZ assignment
    }
  }

  # Convenience list for private-only operations
  private_subnet_keys = [for k, v in local.subnets : k if !v.public]
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-vpc" }
  )
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-igw" }
  )
}

resource "aws_subnet" "subnets" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.public

  tags = merge(
    var.default_tags,
    {
      Name = each.value.name
      Tier = each.value.public ? "public" : "private"
    }
  )
}


resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-public-rt" }
  )
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.subnets["public_a"].id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-nat-eip" }
  )
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.subnets["public_a"].id

  depends_on = [aws_internet_gateway.igw]

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-nat" }
  )
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.default_tags,
    { Name = "${var.project_prefix}-private-rt" }
  )
}

# Modifies the route table aws_route_table.private by inserting a route
resource "aws_route" "private_default" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id
}

resource "aws_route_table_association" "private" {
  for_each = toset(local.private_subnet_keys)

  subnet_id      = aws_subnet.subnets[each.key].id
  route_table_id = aws_route_table.private.id
}

# Trust policy
# EC2 instances are allowed to assume this role
data "aws_iam_policy_document" "ssm_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# The role itself, services will assume this role
resource "aws_iam_role" "ssm" {
  name               = "${var.project_prefix}-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.ssm_assume_role.json
}

# Permission policy
# Attach the managed policy for SSM for the role
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# EC2 instances can’t take a role directly; they attach an instance profile at launch
# The instance profile carries the role
resource "aws_iam_instance_profile" "ssm" {
  name = "${var.project_prefix}-ssm-profile"
  role = aws_iam_role.ssm.name
}

locals {
  instance_definitions = {
    server_a = {
      name                = "${var.project_prefix}-server-a"
      subnet_key          = "public_a"
      security_group_ids  = [aws_security_group.server_a.id]
      associate_public_ip = true
    }
    server_b = {
      name                = "${var.project_prefix}-server-b"
      subnet_key          = "private_b"
      security_group_ids  = [aws_security_group.server_b.id]
      associate_public_ip = false
    }
    server_c = {
      name                = "${var.project_prefix}-server-c"
      subnet_key          = "private_c"
      security_group_ids  = [aws_security_group.server_c.id]
      associate_public_ip = false
    }
    server_d = {
      name                = "${var.project_prefix}-server-d"
      subnet_key          = "private_d"
      security_group_ids  = [aws_security_group.server_d.id]
      associate_public_ip = false
    }
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
resource "aws_instance" "servers" {
  for_each = local.instance_definitions

  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.subnets[each.value.subnet_key].id
  vpc_security_group_ids      = each.value.security_group_ids
  associate_public_ip_address = each.value.associate_public_ip
  iam_instance_profile        = aws_iam_instance_profile.ssm.name
  key_name                    = var.key_pair_name

  tags = merge(
    var.default_tags,
    { Name = each.value.name }
  )
}
