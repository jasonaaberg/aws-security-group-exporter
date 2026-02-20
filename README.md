# AWS Security Group Exporter

A Python script that exports all AWS EC2 Security Groups and their inbound rules to a CSV file for easy review and auditing.

## What This Script Does

This script connects to your AWS account and retrieves all EC2 Security Groups, then exports them to a `security_groups.csv` file with the following information:

| Column | Description |
|--------|-------------|
| **GroupName** | The name of the security group |
| **GroupId** | The unique ID of the security group (e.g., `sg-0123456789abcdef0`) |
| **FromPort** | The starting port of the rule (or "All" for all ports) |
| **ToPort** | The ending port of the rule (or "All" for all ports) |
| **Protocol** | The protocol (tcp, udp, icmp, or "All" for all traffic) |
| **CidrIp** | The source IP range, IPv6 range, or referenced security group |

### How It Works

1. Connects to AWS EC2 using boto3 (AWS SDK for Python)
2. Calls `describe_security_groups()` to retrieve all security groups
3. Iterates through each security group and its inbound rules (`IpPermissions`)
4. Exports each rule to a CSV row, handling:
   - IPv4 CIDR blocks
   - IPv6 CIDR blocks
   - Security group references (displayed as `sg:<group-id>`)
   - Rules with no IP ranges
5. Saves the output to `security_groups.csv` in the same directory as the script

---

## Prerequisites

- Python 3.6+
- boto3 library
- AWS credentials with `ec2:DescribeSecurityGroups` permission

## Installation

1. Clone or download this repository

2. Install the required Python packages:
   ```bash
   pip install boto3 python-dotenv
   ```

   Or use the requirements file:
   ```bash
   pip install -r requirements.txt
   ```

3. **Or use the automated install script** (installs Python 3 if needed + all dependencies):
   ```bash
   ./install.sh
   ```

---

## AWS Credentials Configuration

You have several options for providing AWS credentials:

### Option 1: Using a `.env` File (Recommended for Local Development)

1. Copy the example environment file:
   ```bash
   cp .env.example .env
   ```

2. Edit `.env` and add your credentials:
   ```
   AWS_ACCESS_KEY_ID=your_access_key_here
   AWS_SECRET_ACCESS_KEY=your_secret_key_here
   AWS_DEFAULT_REGION=us-east-1
   ```

3. **Important:** Never commit your `.env` file to version control!

### Option 2: Environment Variables

Set the environment variables directly in your terminal:

**macOS/Linux:**
```bash
export AWS_ACCESS_KEY_ID=your_access_key_here
export AWS_SECRET_ACCESS_KEY=your_secret_key_here
export AWS_DEFAULT_REGION=us-east-1
```

**Windows (Command Prompt):**
```cmd
set AWS_ACCESS_KEY_ID=your_access_key_here
set AWS_SECRET_ACCESS_KEY=your_secret_key_here
set AWS_DEFAULT_REGION=us-east-1
```

**Windows (PowerShell):**
```powershell
$env:AWS_ACCESS_KEY_ID="your_access_key_here"
$env:AWS_SECRET_ACCESS_KEY="your_secret_key_here"
$env:AWS_DEFAULT_REGION="us-east-1"
```

### Option 3: AWS Credentials File

Configure credentials using the AWS CLI:
```bash
aws configure
```

Or manually create/edit `~/.aws/credentials`:
```ini
[default]
aws_access_key_id = your_access_key_here
aws_secret_access_key = your_secret_key_here
```

And `~/.aws/config`:
```ini
[default]
region = us-east-1
```

### Option 4: AWS Named Profiles

If you have multiple AWS accounts, use named profiles:

1. Add a profile to `~/.aws/credentials`:
   ```ini
   [my-profile]
   aws_access_key_id = your_access_key_here
   aws_secret_access_key = your_secret_key_here
   ```

2. Set the profile before running:
   ```bash
   export AWS_PROFILE=my-profile
   python export_security_groups.py
   ```

### Option 5: IAM Roles (EC2/Lambda/ECS)

If running on AWS infrastructure (EC2 instances, Lambda, ECS), attach an IAM role with the required permissions. No credential configuration is needed—boto3 will automatically use the instance/task role.

---

## Required IAM Permissions

The AWS credentials used must have the following minimum permission:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": "ec2:DescribeSecurityGroups",
            "Resource": "*"
        }
    ]
}
```

---

## Usage

1. Ensure your AWS credentials are configured (see options above)

2. Run the script:
   ```bash
   python export_security_groups.py
   ```

3. The script will create `security_groups.csv` in the same directory

4. Open the CSV file in Excel, Google Sheets, or any spreadsheet application

---

## Example Output

```csv
GroupName,GroupId,FromPort,ToPort,Protocol,CidrIp
default,sg-0123456789abcdef0,,,, 
web-servers,sg-0987654321fedcba0,80,80,tcp,0.0.0.0/0
web-servers,sg-0987654321fedcba0,443,443,tcp,0.0.0.0/0
db-servers,sg-1111111111111111,3306,3306,tcp,sg:sg-0987654321fedcba0
internal,sg-2222222222222222,All,All,All,10.0.0.0/8
```

---

## Troubleshooting

### "Unable to locate credentials"
- Ensure you've configured AWS credentials using one of the methods above
- Check that environment variables are set: `echo $AWS_ACCESS_KEY_ID`
- Verify your `.env` file exists and contains valid credentials

### "Access Denied" or "UnauthorizedOperation"
- Your AWS user/role lacks the `ec2:DescribeSecurityGroups` permission
- Contact your AWS administrator to grant the required permission

### "Could not connect to the endpoint URL"
- Check your internet connection
- Verify the AWS region is correct
- If using a VPN or proxy, ensure AWS endpoints are accessible

### Script runs but CSV is empty
- You may not have any security groups in the selected region
- Try setting a different region: `export AWS_DEFAULT_REGION=us-west-2`

---

## Security Best Practices

1. **Never commit credentials** - The `.gitignore` file excludes `.env` files
2. **Use IAM roles** when running on AWS infrastructure
3. **Use least privilege** - Only grant `ec2:DescribeSecurityGroups` permission
4. **Rotate credentials** regularly
5. **Use AWS SSO** or temporary credentials when possible

---

## License

MIT License - Feel free to use and modify as needed.
