mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a", "us-east-1b", "us-east-1c"]
    }
  }
  mock_data "aws_region" {
    defaults = {
      region = "us-east-1"
    }
  }
}

variables {
  project      = "fin"
  environment  = "dev"
  cluster_name = "fin-dev"
}

run "defaults_plan" {
  command = plan
}

run "no_nat_gateway_plans" {
  command = plan

  variables {
    enable_nat_gateway = false
  }

  assert {
    condition     = length(aws_subnet.private) == 3 && length(aws_route_table_association.private) == 3
    error_message = "private subnets must still be planned and associated without NAT"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "no NAT gateway without enable_nat_gateway"
  }
}

run "single_nat_gateway_shares_one_route_table" {
  command = plan

  variables {
    single_nat_gateway = true
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 1 && length(aws_route_table.private) == 1
    error_message = "single NAT gateway must share one private route table"
  }
}
