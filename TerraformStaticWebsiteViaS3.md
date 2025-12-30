# Terraform: Static Website via S3

## variables.tf

```hcl
# Bucket Name
variable "my_bucket" {
  type = string
  description = "Name of the S3 bucket"
  default = "shahid-chicken-bucket-001"
}

# Versioning Stats
variable "versioning_status" {
  type        = string
  description = "S3 bucket versioning status (Enabled or Suspended)"
  default     = "Suspended"

  validation {
    condition     = contains(["Enabled", "Suspended"], var.versioning_status)
    error_message = "versioning_status must be either 'Enabled' or 'Suspended'"
  }
}

# Tags
variable "common_tags" {
  type        = map(string)
  description = "Common tags applied to all resources"
}
```

- **`my_bucket`**
    
    Defines the name of the S3 bucket to be created.
    
- **`versioning_status`**
    
    Controls whether S3 bucket versioning is enabled or suspended, with validation to allow only valid values.
    
- **`common_tags`**
    
    A map of key–value pairs used to apply consistent tags to all resources.
    

## providers.tf

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

```

- **`terraform { required_providers { ... } }`**
    
    Specifies the AWS provider source and constrains the version Terraform is allowed to use.
    
- **`provider "aws"`**
    
    Configures the AWS provider and sets the region where resources will be created.
    

## s3.tf

```hcl
# S3 bucket
resource "aws_s3_bucket" "my_bucket" {
  bucket        = var.my_bucket
  force_destroy = true

  tags = merge(
    var.common_tags,
    {
      Name = "Terraform-static-site"
    }
  )
}

# Static Website Hosting Enabled
resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.my_bucket.id

  index_document {
    suffix = "index.html"
  }
}

# Block Public Access OFF
resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.my_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

#  Bucket Policy
resource "aws_s3_bucket_policy" "bucket_policy" {
  bucket = aws_s3_bucket.my_bucket.id

  policy = jsonencode(
    {
      Version : "2012-10-17",
      Statement : [
        {
          Sid : "PublicReadGetObject",
          Principal : "*",
          Effect : "Allow",
          Action : "s3:GetObject",
          Resource : "arn:aws:s3:::${aws_s3_bucket.my_bucket.id}/*"
        }
      ]
    }
  )
}

# Upload the Entire Website Folder
# Create multiple resource automatically rather than manually creating them one by one.
resource "aws_s3_object" "static_files" {
  bucket = aws_s3_bucket.my_bucket.id

  for_each = fileset("${path.module}/static-website", "**/*")
  key      = each.value

  source = "${path.module}/static-website/${each.value}"
  # We write key because its a set not a map.
  # In a set key and value are the same. 

  # It detects the file extension from the filename and assigns the correct MIME (Content-Type) for S3.
  content_type = lookup(
    {
      html = "text/html"
      css  = "text/css"
      js   = "application/javascript"
      png  = "image/png"
      jpg  = "image/jpeg"
      jpeg = "image/jpeg"
      svg  = "image/svg+xml"
    },
    split(".", each.value)[length(split(".", each.value)) - 1],
    "application/octet-stream"
  )
}
```

- **`aws_s3_bucket`**
    
    Creates an S3 bucket with a specified name, enables force deletion, and applies common and resource-specific tags.
    
- **`aws_s3_bucket_website_configuration`**
    
    Enables static website hosting on the S3 bucket and sets `index.html` as the default page.
    
- **`aws_s3_bucket_public_access_block`**
    
    Disables S3 public access restrictions to allow the bucket to be publicly accessible for website hosting.
    
- **`aws_s3_bucket_policy`**
    
    Attaches a bucket policy that allows public read access (`s3:GetObject`) to all objects in the bucket.
    
- **`aws_s3_object` (static_files)**
    
    Uploads all files from the `static-website` directory to S3 recursively while preserving folder structure and assigning correct MIME types.
    

## outputs.tf

```hcl
output "website_endpoint" {
  value = aws_s3_bucket_website_configuration.website.website_endpoint
}
```

**`website_endpoint` output**

Exposes the S3 static website endpoint URL so it can be easily accessed after Terraform applies the configuration.

## terraform.tfvars

```hcl
my_bucket = "shahid-testing-momo-bucket"

versioning_status = "Enabled"

common_tags = {
  Project     = "Terraform-Learning"
  Environment = "Dev"
  ManagedBy   = "Terraform"
}
```

### Initializing terraform

Initializes the Terraform working directory by downloading required providers, initializing the backend, and preparing the project for planning and applying infrastructure changes.

```hcl
terraform init
```

### Validating the template

```hcl
terraform validate
```

![Screenshot 2025-12-30 at 4.47.10 PM.png](images/Screenshot_2025-12-30_at_4.47.10_PM.png)

### Planning

Generates an execution plan using variables from `terraform.tfvars` to show what infrastructure Terraform will create, change, or destroy.

```hcl
terraform plan -var-file="terraform.tfvars"
```

![Screenshot 2025-12-30 at 6.18.35 PM.png](images/Screenshot_2025-12-30_at_6.18.35_PM.png)

![Screenshot 2025-12-30 at 6.18.49 PM.png](images/Screenshot_2025-12-30_at_6.18.49_PM.png)

### Applying

Applies the planned infrastructure changes using variables from `terraform.tfvars` without requiring manual approval.

```hcl
terraform apply -var-file="terraform.tfvars" -auto-approve
```

![Screenshot 2025-12-30 at 6.21.33 PM.png](images/Screenshot_2025-12-30_at_6.21.33_PM.png)

## Outputs

```hcl
terraform output
```

![Screenshot 2025-12-30 at 6.22.40 PM.png](images/Screenshot_2025-12-30_at_6.22.40_PM.png)

## Website

![Screenshot 2025-12-30 at 6.22.01 PM.png](images/Screenshot_2025-12-30_at_6.22.01_PM.png)

## AWS Console

![Screenshot 2025-12-30 at 6.25.24 PM.png](images/Screenshot_2025-12-30_at_6.25.24_PM.png)

![Screenshot 2025-12-30 at 6.25.40 PM.png](images/Screenshot_2025-12-30_at_6.25.40_PM.png)

![Screenshot 2025-12-30 at 6.25.53 PM.png](images/Screenshot_2025-12-30_at_6.25.53_PM.png)