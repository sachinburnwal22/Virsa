output "vpc_id" {
  description = "ID of the Virasa VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "app_server_public_ip" {
  description = "Public IP address of the Virasa application server"
  value       = aws_instance.app.public_ip
}

output "app_server_private_ip" {
  description = "Private IP address of the Virasa application server"
  value       = aws_instance.app.private_ip
}

output "monitoring_server_public_ip" {
  description = "Public IP address of the Nagios monitoring server"
  value       = aws_instance.monitoring.public_ip
}

output "monitoring_server_private_ip" {
  description = "Private IP address of the Nagios monitoring server"
  value       = aws_instance.monitoring.private_ip
}

output "virasa_http_url" {
  description = "Public HTTP URL for the Virasa application"
  value       = "http://${aws_instance.app.public_ip}"
}

output "nagios_ui_url" {
  description = "Restricted Nagios Core Web UI URL (accessible only from my_ip_cidr)"
  value       = "http://${aws_instance.monitoring.public_ip}/nagios"
}
