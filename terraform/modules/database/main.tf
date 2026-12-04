resource "aws_db_instance" "this" {
  identifier                  = var.identifier
  engine                      = "postgres"
  instance_class              = var.instance_class
  allocated_storage           = var.allocated_storage
  storage_encrypted           = true
  kms_key_id                  = var.kms_key_id
  username                    = var.master_username
  manage_master_user_password = true
  db_subnet_group_name        = var.db_subnet_group_name
  vpc_security_group_ids      = var.vpc_security_group_ids
  publicly_accessible         = false
  backup_retention_period     = 7
  deletion_protection         = var.deletion_protection
  skip_final_snapshot         = false
  final_snapshot_identifier   = "${var.identifier}-final"
  copy_tags_to_snapshot       = true
  tags                        = var.tags
}
