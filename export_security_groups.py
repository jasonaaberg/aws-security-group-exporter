import csv
import boto3
import os

# Load environment variables from .env file if it exists
try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass  # python-dotenv not installed, use standard env vars

def export_security_groups():
    ec2 = boto3.client("ec2")
    response = ec2.describe_security_groups()

    output_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "security_groups.csv")

    with open(output_path, "w", newline="") as csvfile:
        writer = csv.writer(csvfile)
        writer.writerow(["GroupName", "GroupId", "FromPort", "ToPort", "Protocol", "CidrIp"])

        for sg in response["SecurityGroups"]:
            name = sg["GroupName"]
            sg_id = sg["GroupId"]

            if not sg["IpPermissions"]:
                writer.writerow([name, sg_id, "", "", "", ""])
                continue

            for rule in sg["IpPermissions"]:
                from_port = rule.get("FromPort", "All")
                to_port = rule.get("ToPort", "All")
                protocol = rule.get("IpProtocol", "")
                if protocol == "-1":
                    protocol = "All"

                cidrs = [r["CidrIp"] for r in rule.get("IpRanges", [])]
                cidrs += [r["CidrIpv6"] for r in rule.get("Ipv6Ranges", [])]

                if not cidrs:
                    # Rule references another security group instead of a CIDR
                    sg_refs = [
                        g.get("GroupId", "Unknown")
                        for g in rule.get("UserIdGroupPairs", [])
                    ]
                    for ref in sg_refs:
                        writer.writerow([name, sg_id, from_port, to_port, protocol, f"sg:{ref}"])
                    if not sg_refs:
                        writer.writerow([name, sg_id, from_port, to_port, protocol, "None"])
                else:
                    for cidr in cidrs:
                        writer.writerow([name, sg_id, from_port, to_port, protocol, cidr])

    print(f"Exported to {output_path}")

if __name__ == "__main__":
    export_security_groups()
