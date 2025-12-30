
# Terraform S3 Static Website Hosting

This project uses **Terraform** to deploy a **static website on Amazon S3**.  
It provisions an S3 bucket, enables static website hosting, configures public access, uploads website files, and outputs the website URL.

---

## 📁 Project Structure

```
.
├── providers.tf
├── variables.tf
├── s3.tf
├── outputs.tf
├── terraform.tfvars
├── static-website/
│   ├── index.html
│   ├── css/
│   │   └── styles.css
│   └── images/
│       └── *.png
```

---

## 🚀 What This Project Does

- Creates an S3 bucket using Terraform
- Enables static website hosting
- Configures public access for website content
- Uploads all website files automatically
- Sets correct MIME types for files
- Outputs the website endpoint URL

---

## 🔧 Prerequisites

- AWS Account
- AWS CLI configured (`aws configure`)
- Terraform installed (`terraform --version`)

---

## 🧩 Terraform Configuration Overview

### Providers
Defines AWS as the required provider and sets the deployment region.

### Variables
- `my_bucket` – Name of the S3 bucket
- `versioning_status` – Enables or suspends bucket versioning
- `common_tags` – Tags applied to all resources

### Resources
- `aws_s3_bucket` – Creates the S3 bucket
- `aws_s3_bucket_website_configuration` – Enables website hosting
- `aws_s3_bucket_public_access_block` – Allows public access
- `aws_s3_bucket_policy` – Grants public read access
- `aws_s3_object` – Uploads all website files recursively

### Outputs
- `website_endpoint` – Displays the S3 website URL

---

## ▶️ How to Deploy

### 1. Initialize Terraform
```bash
terraform init
```

### 2. Review the Execution Plan
```bash
terraform plan -var-file="terraform.tfvars"
```

### 3. Apply the Configuration
```bash
terraform apply -var-file="terraform.tfvars" -auto-approve
```

---

## 🌐 Access the Website

After deployment, Terraform will output the website endpoint:

```
http://<bucket-name>.s3-website-<region>.amazonaws.com
```

Open this URL in your browser to view the site.

---

## 🧹 Cleanup

To destroy all created resources:

```bash
terraform destroy -var-file="terraform.tfvars"
```

---

## 📌 Notes

- S3 static website hosting requires public access
- Terraform state and `.tfvars` files should not be committed to GitHub
- This project is ideal for learning Terraform and AWS S3 fundamentals

---

## 📚 Learning Goals

- Infrastructure as Code (IaC)
- Terraform resource lifecycle
- AWS S3 static website hosting
- Best practices for Terraform projects

---

## 👤 Author

**Karim Shahid**  
Learning Terraform & DevOps 🚀
