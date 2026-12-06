# aws
Prepares AWS prerequisites for CLI

## configure
Creates route53 and s3-bucket if missing in user AWS account by following scenario:

1. Read value for `HUB_DOMAIN_NAME`
2. Create route53 hosted zone if missing (value `HUB_DOMAIN_NAME`)
3. Create s3 bucket (acl private) if missing (value: `<aws-account-id>.hubctl`; an existing `<aws-account-id>.superhub.io` bucket is reused)
4. Store facts in `.env`
