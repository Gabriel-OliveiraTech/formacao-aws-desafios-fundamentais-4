#!/usr/bin/env bash

set -euo pipefail

. ligar-bia-dev-porteiro.sh
. parar-bia-dev-porteiro.sh

# ===== ARGUMENTOS =====
EC2_NAME="$1"     # Tag Name da EC2 (porteiro)
RDS_NAME="$2"     # DB Identifier do RDS
LOCAL_PORT=5433
REMOTE_PORT=5432
# =====================

ligar_bia_dev_porteiro "$EC2_NAME"

if [[ -z "${EC2_NAME:-}" || -z "${RDS_NAME:-}" ]]; then
  echo "Uso: $0 <nome-ec2> <nome-rds>"
  exit 1
fi

echo "Procurando EC2 com Name=$EC2_NAME ..."

# Descobre Instance ID e AZ pela tag Name
read INSTANCE_ID AZ <<< "$(aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=$EC2_NAME" "Name=instance-state-name,Values=running" \
  --query "Reservations[0].Instances[0].[InstanceId,Placement.AvailabilityZone]" \
  --output text)"

if [[ -z "$INSTANCE_ID" || "$INSTANCE_ID" == "None" ]]; then
  echo "Erro: EC2 com Name=$EC2_NAME não encontrada ou não está running"
  exit 1
fi

REGION="${AZ::-1}"

echo "EC2 encontrada:"
echo "  InstanceId: $INSTANCE_ID"
echo "  Região:     $REGION"

# Descobre endpoint do RDS
echo "Procurando RDS $RDS_NAME ..."

RDS_ENDPOINT="$(aws rds describe-db-instances \
  --region "$REGION" \
  --db-instance-identifier "$RDS_NAME" \
  --query "DBInstances[0].Endpoint.Address" \
  --output text)"

if [[ -z "$RDS_ENDPOINT" || "$RDS_ENDPOINT" == "None" ]]; then
  echo "Erro: RDS $RDS_NAME não encontrado"
  exit 1
fi

echo "RDS endpoint: $RDS_ENDPOINT"


echo "================================================================"
echo "Abrindo túnel SSM:"
echo "  localhost:${LOCAL_PORT} → ${RDS_ENDPOINT}:${REMOTE_PORT}"
echo "================================================================"


sleep 60

aws ssm start-session \
  --region "$REGION" \
  --target "$INSTANCE_ID" \
  --document-name "AWS-StartPortForwardingSessionToRemoteHost" \
  --parameters "host=$RDS_ENDPOINT,portNumber=$REMOTE_PORT,localPortNumber=$LOCAL_PORT"

parar_bia_dev_porteiro "$EC2_NAME" 