import { AppRunnerClient, PauseServiceCommand } from "@aws-sdk/client-apprunner";

const client = new AppRunnerClient({ region: "ap-southeast-1" });

const params = {
  ServiceArn: "arn:aws:apprunner:ap-southeast-1:092318301320:service/spmsapprunnerC0A10754-xWCt2vybnuBd/687d8ebf7367465ba0018e17823473e4"
};
const command = new PauseServiceCommand(params);

export const handler = async(event) => {
    const response = {
        statusCode: 200,
        body: JSON.stringify('Hello from Lambda!'),
    };
    // async/await.
    try {
      const data = await client.send(command);
      response.body = data;
      // process data.
    } catch (error) {
      // error handling.
      response.statusCode = 500;
      response.body = error;
    }

    return response;
};
