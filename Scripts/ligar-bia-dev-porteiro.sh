#!/usr/bin/env bash

function ligar_bia_dev_porteiro() {
local nome=$1

instance_id=$(aws ec2 describe-instances --query 'Reservations[].Instances[].InstanceId' --filters "Name=tag:Name,Values=$nome" --output text)

if [ -z "$instance_id" ]; then
    echo ">[ERRO] Nenhuma instância encontrada com o nome: $nome"
    exit 1
fi

status=$(aws ec2 describe-instances --instance-ids $instance_id --query 'Reservations[].Instances[].State.Name' --output text)
if [ "$status" == "running" ]; then
    echo ">[INFO] A instância: $nome já está em execução"
    return 0
fi

echo "==============================================="
echo "Iniciando a instância com ID: $instance_id"
echo "==============================================="

echo "> [INFO] Status atual da instância: "
aws ec2 start-instances --instance-ids $instance_id

}
# Executa a função com o parâmetro passado
ligar_bia_dev_porteiro "$1"
