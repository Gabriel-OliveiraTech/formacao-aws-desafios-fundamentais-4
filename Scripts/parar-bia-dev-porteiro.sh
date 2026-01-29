function parar_bia_dev_porteiro() {
local nome=$1

instance_id=$(aws ec2 describe-instances --query 'Reservations[].Instances[].InstanceId' --filters "Name=tag:Name,Values=$nome" --output text)
aws ec2 stop-instances  --instance-ids $instance_id

if [ -z "$instance_id" ]; then
    echo ">[ERRO] Nenhuma instância encontrada com o nome: $nome"
    exit 1
fi

#se a instance estiver stopped, exibe mensagem e sai
status=$(aws ec2 describe-instances --instance-ids $instance_id --query 'Reservations[].Instances[].State.Name' --output text)
if [ "$status" == "stopped" ]; then
    echo ">[INFO] A instância: $nome já está parada"
    return 0
fi

echo "Parando a instância: $nome"

}

parar_bia_dev_porteiro "$1"