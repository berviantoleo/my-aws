import boto3
region = 'ap-southeast-3'
# mc, sub, 
instances = ['i-01f5a7f360f6f865d', 'i-07ded7af258b8ca96', 'i-02cc6d351d7c8bc19']
ec2 = boto3.client('ec2', region_name=region)

def lambda_handler(event, context):
    status = ec2.stop_instances(InstanceIds=instances)
    print('stoped your instances: ' + str(instances))
    return {
        'metadata': status['ResponseMetadata'],
    }


