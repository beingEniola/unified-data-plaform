resource "aws_iam_role_policy" "snowflake_s3_access_policy" {
  name = "snowflake_s3_access_policy"
  role = aws_iam_role.snowflake_s3_access_role.id

  policy = jsonencode({
 "Version": "2012-10-17",
 "Statement": [
     {
         "Effect": "Allow",
         "Action": [
           "s3:PutObject",
           "s3:GetObject",
           "s3:GetObjectVersion",
           "s3:DeleteObject",
           "s3:DeleteObjectVersion"
         ],
         "Resource": "arn:aws:s3:::cdebite-data-lake-bucket*"
     },
     {
         "Effect": "Allow",
         "Action": [
             "s3:ListBucket",
             "s3:GetBucketLocation"
         ],
         "Resource": "arn:aws:s3:::cdebite-data-lake-bucket*"
     }
 ]
})
}