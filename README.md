# DxMarch's Homelab on OCI
This is my Homelab setup using an Oracle Cloud Infrastructre free tier instance.

## OCI Setup

1. **Download the zip file from releases**

2. **Log in to Oracle Cloud Console and go to stacks**
<p align="center"><img src="docs/to_stacks.png" width="600"/></p>

3. **Click** `create stack`
<p align="center"><img src="docs/create_stack.png" width="600"/></p>

4. **Upload the stack** — Upload the `homelab_stack.zip` file you downloded.
<p align="center"><img src="docs/upload_zip.png" width="600"/></p>

5. **Naming** — Give your stack a name
<p align="center"><img src="docs/name_stack.png" width="600"/></p>

6. **Configure stack settings** — Fill in the required configuration fields.
<p align="center"><img src="docs/config_fill.png" width="600"/></p>

6. **Review and apply** — Check apply and click create.
<p align="center"><img src="docs/apply_create.png" width="600"/></p>

7. **After creation** - note your public IP and copy the private SSH key if you chose to generate one.
   - On Windows: Save in `%USERPROFILE%\.ssh\id_rsa`
   - On Linux: Save the key as `~/.ssh/id_rsa` and set permissions with `chmod 600 ~/.ssh/id_rsa`
   - (Optional) For convenience, you can add the key to your SSH agent with `ssh-add ~/.ssh/id_rsa` (Linux/macOS), `ssh-add %USERPROFILE%\.ssh\id_rsa` (Windows Command Prompt), or `ssh-add $env:USERPROFILE\.ssh\id_rsa` (Windows PowerShell)
<p align="center"><img src="docs/outputs.png" width="600"/></p>


## Headscale
Go to `https://<your_domain>/admin` to setup all your Headscale stuff.
Follow [this video](https://youtu.be/DI4JFrBOBZs?si=ePZ8bGZ-ct-9wKk6&t=829) for nice guide (admin guide at 13:50).

## DDNS or reserved IP
By default Oracle uses an ephemral (short lived) public IP. We can either reserve it to always have the same IP and add an A record in or domain name provider. Or if the provider supports it use Dynamic-DNS. If you want 

### No-IP DDNS
For this you need to ssh into the server. So make sure you added the key to your computer.

1. Create an account on [No-IP](https://www.noip.com/sign-up)

2. Click on `create hostname`
<p align="center"><img src="docs/no-ip1.png" width="600"/></p>

3. Create new DDNS with public IP and name you chose previously.
<p align="center"><img src="docs/no-ip2.png" width="795"/></p>

4. Follow the prompts and write down the username and password generated.
<p align="center">
  <img src="docs/no-ip3(1).png" width="265"/>
  <img src="docs/no-ip3(2).png" width="265"/>
  <img src="docs/no-ip3(3).png" width="265"/>
</p>

5. Connect with SSH:
    ```shell
    ssh ubuntu@<your_domain>.ddns.net
    ```

6. Run Dynamic Update Client (DUC) setup script and when prompted type the user and password you noted from No-IP
    ```shell
    sudo ./no-ip-duc.sh
    ```

## OCI Homelab Naming Conventions
Naming conventions used for resources within your Oracle Cloud Infrastructure (OCI) homelab environment. Adhering to these conventions ensures consistency, clarity, and simplifies the management and identification of your cloud resources.

### Naming Convention Principles
* **Prefixes:** Each resource name begins with a standard, lowercase prefix that clearly identifies its type.
* **Separators:** Use hyphens (`-`) as separators between words or components within a name.
* **Descriptive:** Names should be descriptive and clearly reflect the resource's function, purpose, or the service it supports.
* **Lowercase:** All names should be in lowercase to maintain uniformity.

### Resource Naming Breakdown
| Resource Type | Prefix | Description | Example Name | 
 | ----- | ----- | ----- | ----- | 
| **Virtual Cloud Network** | `vcn-` | Identifies the main network container. | `vcn-homelab` | 
| **Subnet** | `sn-` | Identifies a subnet within a VCN. The name indicates its purpose (e.g., public/private, web/db). | `sn-web-publ` | 
| **Network Security Group** | `nsg-` | Identifies a Network Security Group. The name describes the specific resource or group of resources it protects. | `nsg-docker-main` | 
| **Compute Instance (VM)** | `vm-` | Identifies a compute instance. The name reflects its primary role or the main application it hosts. | `vm-homelab` | 
| **DNS Label (Subnet)** | *(n/a)* | A short, unique name used for a subnet's DNS records, forming part of the FQDN. | `webpubl` | 
| **DNS Hostname (Instance)** | *(n/a)* | The hostname assigned to an instance for private DNS resolution within the VCN. | `docker-main` | 

## Sources
- Based on the OCI Dev stack