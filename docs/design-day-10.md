# Day 10 ADR: Direct VPC Egress vs. Serverless VPC Access Connector

## Context
The `opsdesk-api` Cloud Run service needs a private network path to reach future internal resources (such as a private Cloud SQL database) without sending traffic over the public internet.

## Decision
We created a custom-mode VPC (`opsdesk-vpc`) with a regional subnet in `us-central1` (`10.20.0.0/24`, 252 usable IPs, Private Google Access enabled) and connected `opsdesk-api` using **Direct VPC Egress** set to `PRIVATE_RANGES_ONLY`.

## Comparison
| Factor | Direct VPC Egress (Chosen) | Serverless VPC Access Connector |
| :--- | :--- | :--- |
| **How it works** | Connects Cloud Run directly to the VPC subnet | Routes traffic through managed VM instances (a middleman) |
| **Cost** | $0 extra infrastructure cost | Billed 24/7 for underlying VM instances |
| **Performance** | Lower latency, higher throughput | Extra network hop; can bottleneck under heavy load |
| **IP Usage** | Consumes subnet IPs as instances scale | Uses a fixed `/28` range for the connector |

## Consequences
* **Pros:** Lower cost, simpler Terraform configuration, and better performance.
* **Cons:** Must monitor subnet IP capacity if `opsdesk-api` scales to very high instance counts in the future.