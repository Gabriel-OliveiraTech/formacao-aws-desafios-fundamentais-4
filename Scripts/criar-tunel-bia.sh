#!/usr/bin/env bash
. ligar-bia-dev-porteiro.sh
. parar-bia-dev-porteiro.sh

set -euo pipefail

EC2_NAME=$1
LOCAL_PORT="3002"
REMOTE_PORT="3001"

ligar_bia_dev_porteiro "$EC2_NAME"

echo "Procurando EC2 running com tag Name=$EC2_NAME ..."

read INSTANCE_ID AZ <<< "$(aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=$EC2_NAME" "Name=instance-state-name,Values=running" \
  --query "Reservations[0].Instances[0].[InstanceId,Placement.AvailabilityZone]" \
  --output text)"

if [[ -z "${INSTANCE_ID:-}" || "$INSTANCE_ID" == "None" ]]; then
  echo "Erro: não encontrei EC2 running com Name=$EC2_NAME"
  exit 1
fi

REGION="${AZ::-1}"

echo "================================================================"
echo "EC2: $INSTANCE_ID | Região: $REGION"
echo "Abrindo túnel: localhost:${LOCAL_PORT} -> ${EC2_NAME}:${REMOTE_PORT} (via SSM)"
echo "================================================================"

sleep 60

aws ssm start-session \
  --region "$REGION" \
  --target "$INSTANCE_ID" \
  --document-name "AWS-StartPortForwardingSession" \
  --parameters "portNumber=$REMOTE_PORT,localPortNumber=$LOCAL_PORT"

parar_bia_dev_porteiro "$EC2_NAME"