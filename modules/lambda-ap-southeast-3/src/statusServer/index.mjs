import { DescribeInstancesCommand, EC2Client } from "@aws-sdk/client-ec2";

export const handler = async(event) => {
    let ec2Client = new EC2Client();
    const result = await ec2Client.send(new DescribeInstancesCommand({
        "InstanceIds": [
            "i-01f5a7f360f6f865d",
            "i-07ded7af258b8ca96",
            "i-02cc6d351d7c8bc19"
          ]
    }));
    console.log(result);
    // TODO implement
    const response = {
        statusCode: 200,
        body: JSON.stringify('Hello from Lambda!'),
    };
    return response;
};
