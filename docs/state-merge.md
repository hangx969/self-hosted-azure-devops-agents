# 合并两个老仓库的 state

两个 root 合成一个之后，流水线也合成了一条，state 只剩一份。模块目录名和模块调用名都没有改，所以**每一条 state 地址都原样保留**，只需要把两个 state 文件合成一个，不用逐条 rename。

如果老仓库没有留下 state（线上资源不是这两个仓库部署的），跳过本文，直接跑 infra 流水线。

## 1. 确认 backend 里有没有 state

```bash
az storage blob list --account-name satfstate --container-name state --auth-mode login -o table
az storage blob list --account-name satfstateagents --container-name tfstate --auth-mode login -o table
```

镜像侧的 key 是 `image-backend.tfstate`，agent 侧是 `agents.tfstate`。

## 2. 拉下来

```bash
az storage blob download --account-name satfstate -c state \
  -n image-backend.tfstate -f a.tfstate --auth-mode login
az storage blob download --account-name satfstateagents -c tfstate \
  -n agents.tfstate -f b.tfstate --auth-mode login
```

## 3. 把镜像侧整块移进 agent 侧

```bash
terraform state mv -state=a.tfstate -state-out=b.tfstate \
  module.shared_image_gallery module.shared_image_gallery
terraform state mv -state=a.tfstate -state-out=b.tfstate \
  module.shared_image module.shared_image
terraform state mv -state=a.tfstate -state-out=b.tfstate \
  module.storage-backend module.storage-backend
```

老 root 里的 `data.azurerm_subscription.current` 已经不在新配置里，不要移。

## 4. 推回去

```bash
terraform init \
  -backend-config="resource_group_name=rg-agents-backend" \
  -backend-config="storage_account_name=satfstateagents" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=agents.tfstate"
terraform state push b.tfstate
```

## 5. 核对

```bash
terraform state list
terraform plan
```

`plan` 应该没有要改的资源。两个私有终结点的 `private_dns_zone_group` 被 `ignore_changes` 忽略，手工绑定的 DNS 配置不会被 Terraform 覆盖。
