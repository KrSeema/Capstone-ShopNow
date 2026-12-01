output "eks_cluster_name" {
  value = aws_eks_cluster.shopnow_eks.name
}

output "eks_cluster_endpoint" {
  value = aws_eks_cluster.shopnow_eks.endpoint
}

output "vpc_id" {
  value = aws_vpc.shopnow_vpc.id
}