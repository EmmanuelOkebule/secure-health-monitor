# Network Plan

## VPC
- Name: health-monitor-vpc
- CIDR: 10.0.0.0/16

## Subnets
| Name      | CIDR        | Type    | AZ        |
|-----------|-------------|---------|-----------|
| public-a  | 10.0.1.0/24 | Public  | eu-north-1a |
| private-a | 10.0.2.0/24 | Private | eu-north-1a |
| private-b | 10.0.3.0/24 | Private | eu-north-1b |

## Routing
- public-rt: 0.0.0.0/0 -> internet gateway (health-monitor-igw), associated with public-a
- private-rt: local route only, associated with private-a and private-b

## Security groups
- web-sg: SSH (22) from my IP only; HTTP (80) from anywhere
- db-sg: MySQL (3306) from web-sg only

## NACL (private subnets)
- Inbound: allow TCP 3306 from 10.0.1.0/24
- Outbound: allow TCP 1024-65535 to 10.0.1.0/24
- Everything else denied (stateless, so both directions are needed)
