output "address" {
  description = "Database hostname."
  value       = aws_db_instance.this.address
}

output "port" {
  description = "Database port."
  value       = aws_db_instance.this.port
}

output "master_user_secret_arn" {
  description = "ARN of the AWS-managed master credentials secret."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
