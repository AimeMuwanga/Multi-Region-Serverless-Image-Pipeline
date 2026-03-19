**Multi-Region Serverless Image Processing Pipeline**
An event-driven, high-availability cloud system built on AWS that automatically resizes and optimizes images globally.

**Architecture**
*Global Entry:* S3 Multi-Region Access Point (MRAP) for low-latency uploads.

*Data Consistency:* S3 Cross-Region Replication (CRR) for regional redundancy.

*Compute:* Regional AWS Lambda functions (Python/Pillow) for local processing.

*Infrastructure:* 100% defined as code using Terraform.

**Key Features**
*Active-Active Availability:* Operates across us-east-1 and eu-west-1.

*Event-Driven:* Zero idle costs; Lambda only triggers on file upload.

*Infinite Loop Prevention:* Uses S3 prefix filtering to separate raw and processed data.

*Global Routing:* Automatically routes traffic to the nearest healthy AWS region.

**Tech Stack**
*Cloud:* AWS (S3, Lambda, API Gateway, IAM, CloudWatch)

*IaC:* Terraform

*Language:* Python (Pillow library)