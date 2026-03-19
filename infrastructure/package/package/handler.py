import json
import boto3
from PIL import Image
import io
import os

s3 = boto3.client("s3")

THUMBNAIL_SIZE = (256, 256)

def lambda_handler(event, context):

    for record in event["Records"]:

        bucket = record["s3"]["bucket"]["name"]
        key = record["s3"]["object"]["key"]

        if not key.startswith("uploads/"):
            continue

        try:
            response = s3.get_object(Bucket=bucket, Key=key)
            image_content = response["Body"].read()

            image = Image.open(io.BytesIO(image_content))
            image.thumbnail(THUMBNAIL_SIZE)

            buffer = io.BytesIO()
            image_format = image.format if image.format else "JPEG"

            image.save(buffer, image_format)
            buffer.seek(0)

            filename = key.split("/")[-1]
            new_key = f"processed/{filename}"

            s3.put_object(
                Bucket=bucket,
                Key=new_key,
                Body=buffer,
                ContentType=f"image/{image_format.lower()}"
            )

            print(f"Processed image saved to {new_key}")

        except Exception as e:
            print(f"Error processing {key}: {str(e)}")

    return {
        "statusCode": 200,
        "body": json.dumps("Image processed successfully")
    }