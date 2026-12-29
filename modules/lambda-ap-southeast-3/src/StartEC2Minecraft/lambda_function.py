import boto3
region = 'ap-southeast-3'
instances = ['i-01f5a7f360f6f865d']
ec2 = boto3.client('ec2', region_name=region)

def masking(element):
    element['InstanceId'] = '******'
    return element

def lambda_handler(event, context):
    status = ec2.start_instances(InstanceIds=instances)
    print('started your instances: ' + str(instances))
    return {
        'message': 'Success',
        'metadata': status['ResponseMetadata'],
        'instances': list(map(masking, status['StartingInstances']))
    }

