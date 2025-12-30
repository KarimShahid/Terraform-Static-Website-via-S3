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