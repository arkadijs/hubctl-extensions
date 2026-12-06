# azure
Prepares Azure prerequisites for CLI

## configure
Creates DNX zone and storage account with blob container if missing in current subscription:

1. Read value for `HUB_DOMAIN_NAME`
2. Create Azure DNS zone if missing (value `HUB_DOMAIN_NAME`)
3. Create storage account and private blob container if missing (value: `hubctl<first part of subscription id>`)
4. Store facts in `.env`
