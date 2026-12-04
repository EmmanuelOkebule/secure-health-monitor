import os
import urllib.parse
from datetime import datetime, timezone

import boto3

table = boto3.resource("dynamodb").Table(os.environ["TABLE"])
sns = boto3.client("sns")

def lambda_handler(event, context):
    for rec in event["Records"]:
        bucket = rec["s3"]["bucket"]["name"]
        key = urllib.parse.unquote_plus(rec["s3"]["object"]["key"])
        size = rec["s3"]["object"].get("size", 0)

        table.put_item(Item={
            "object_key": key,
            "bucket": bucket,
            "size_bytes": size,
            "uploaded_at": datetime.now(timezone.utc).isoformat(),
        })

        if size < 200:  # an empty or corrupt archive looks wrong
            sns.publish(
                TopicArn=os.environ["TOPIC_ARN"],
                Subject="Suspicious log archive",
                Message=f"{key} is only {size} bytes. Check the archive job.",
            )
    return {"status": "ok"}
