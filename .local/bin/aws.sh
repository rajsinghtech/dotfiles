aws_sso() {
    # Define colors using ANSI escape codes for Zsh
    local reset='\033[0m'
    local bold='\033[1m'
    local dim='\033[2m'
    local green='\033[32m'
    local blue='\033[34m'
    local yellow='\033[33m'
    local red='\033[31m'
    local cyan='\033[36m'

    # Handle profile argument
    local profile="rs-ts-sandbox"
    if [ $# -gt 0 ]; then
        profile="$1"
    fi

    # Show header
    echo -e "${bold}🔒 Initiating AWS SSO Login Process${reset}"
    echo -e "${dim}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${reset}"

    # Perform SSO login
    if ! aws sso login --profile "$profile"; then
        echo -e "${red}❌ SSO login failed${reset}"
        return 1
    fi

    # Get SSO session information
    echo -e "${dim}📂 Locating SSO cache directory...${reset}"
    local sso_cache_dir=~/.aws/sso/cache
    local token_file=$(find "$sso_cache_dir" -name "*.json" -type f -exec ls -t {} + 2>/dev/null | head -1)

    if [ -z "$token_file" ]; then
        echo -e "${red}❌ No SSO token file found. Please run 'aws sso login' first${reset}"
        return 1
    fi

    # Extract token information
    echo -e "${dim}🔑 Extracting SSO token information...${reset}"
    local access_token=$(jq -r '.accessToken' "$token_file")
    local sso_region=$(jq -r '.region' "$token_file")

    # Get account ID and role name
    local account_id=$(aws configure get sso_account_id --profile "$profile")
    local role_name=$(aws configure get sso_role_name --profile "$profile")

    if [ -z "$account_id" ] || [ -z "$role_name" ]; then
        echo -e "${red}❌ Could not find account ID or role name in AWS config${reset}"
        return 1
    fi

    # Get temporary credentials
    echo -e "${dim}🔄 Fetching temporary AWS credentials...${reset}"
    local role_creds=$(aws sso get-role-credentials \
        --profile "$profile" \
        --account-id "$account_id" \
        --role-name "$role_name" \
        --access-token "$access_token" \
        --region "$sso_region" \
        --no-cli-pager)

    if [ $? -ne 0 ]; then
        echo -e "${red}❌ Failed to get role credentials${reset}"
        return 1
    fi

    # Export AWS credentials
    export AWS_ACCESS_KEY_ID=$(echo "$role_creds" | jq -r '.roleCredentials.accessKeyId')
    export AWS_SECRET_ACCESS_KEY=$(echo "$role_creds" | jq -r '.roleCredentials.secretAccessKey')
    export AWS_SESSION_TOKEN=$(echo "$role_creds" | jq -r '.roleCredentials.sessionToken')
    export AWS_REGION="$sso_region"
    export AWS_PROFILE="$profile"

    # Show success message
    echo -e "${dim}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${reset}"
    echo -e "${green}✅ AWS Credentials Successfully Exported!${reset}"
    echo
    echo -e "${bold}Profile Details:${reset}"
    echo -e "${cyan}▸ Profile:    ${reset}${yellow}${profile}${reset}"
    echo -e "${cyan}▸ Account ID: ${reset}${yellow}${account_id}${reset}"
    echo -e "${cyan}▸ Role:       ${reset}${yellow}${role_name}${reset}"
    echo -e "${cyan}▸ Region:     ${reset}${yellow}${sso_region}${reset}"

    # Format and show expiration time
    local expiration=$(echo "$role_creds" | jq -r '.roleCredentials.expiration')
    local expiration_formatted=$(date -r "$expiration" "+%Y-%m-%d %H:%M:%S")
    echo -e "${cyan}▸ Expires:    ${reset}${yellow}${expiration_formatted}${reset}"

    echo -e "${dim}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${reset}"
    echo -e "${dim}🔔 Tip: Run 'aws sts get-caller-identity' to verify credentials${reset}"
}