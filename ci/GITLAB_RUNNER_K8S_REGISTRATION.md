# Kubernetes 环境下 GitLab Runner 注册指南

本文档提供在 Kubernetes 环境下为 GitLab CI/CD 流水线注册 Runner 的详细步骤和配置方法。

## 1. 准备工作

### 1.1 获取 GitLab Runner 注册令牌

在 GitLab 项目页面中：

1. 导航至 **Settings** > **CI/CD** > **Runners**
2. 找到 **Set up a specific Runner manually** 部分
3. 复制 **Registration token**（注册令牌）
4. 同时记录 GitLab 实例的 URL（例如：`https://gitlab.example.com`）

### 1.2 确保 Kubernetes 环境已就绪

- 确认 `kubectl` 命令行工具已正确配置并能连接到目标集群
- 确认集群中有足够的权限创建命名空间、部署和服务账户

## 2. 使用 Helm 注册 GitLab Runner

### 2.1 安装 Helm（如果尚未安装）

```bash
# 下载并安装 Helm
curl https://raw.githubusercontent.com/helm/helm/master/scripts/get-helm-3 | bash

# 验证 Helm 安装
helm version
```

### 2.2 添加 GitLab Runner Helm 仓库

```bash
helm repo add gitlab https://charts.gitlab.io
helm repo update
```

### 2.3 创建命名空间

```bash
kubectl create namespace gitlab-runner
```

### 2.4 创建 values.yaml 配置文件

```yaml
## GitLab Runner Config Values
## 请根据实际环境修改以下配置

## GitLab Runner 注册信息
gitlabUrl: https://gitlab.example.com  # 替换为您的 GitLab URL
runnerRegistrationToken: "YOUR_REGISTRATION_TOKEN"  # 替换为之前复制的注册令牌

## Runner 标签
tags: "k8s-runner,docker-executor"  # 可根据需要自定义标签

## Runner 执行器类型
executor: kubernetes

## Kubernetes 执行器配置
kubernetes:
  # Kubernetes 命名空间
  namespace: gitlab-runner
  # 镜像拉取策略
  imagePullPolicy: IfNotPresent
  # 构建容器资源限制
  resources:
    limits:
      memory: 2Gi
      cpu: 1
    requests:
      memory: 1Gi
      cpu: 500m
  # 服务账户名称
  serviceAccountName: gitlab-runner
  # 镜像拉取密钥（如有私有仓库需要）
  # imagePullSecrets:
  #   - name: regcred
  # Pod 安全上下文
  podSecurityContext:
    runAsUser: 100
    fsGroup: 65533
  # 构建容器安全上下文
  containerSecurityContext:
    privileged: true  # 如果需要 Docker in Docker 功能，设为 true

## Runner 并发数
concurrent: 3  # 根据集群资源调整

## Runner 缓存配置
## 如果需要缓存功能，可启用以下配置
# cache:
#   type: s3
#   s3:
#     serverAddress: s3.amazonaws.com
#     bucketName: runner-cache
#     bucketLocation: us-east-1
#     insecure: false
```

### 2.5 使用 Helm 安装 GitLab Runner

```bash
helm install gitlab-runner gitlab/gitlab-runner \
  --namespace gitlab-runner \
  --values values.yaml
```

## 3. 使用 YAML 文件直接注册（备选方法）

### 3.1 创建服务账户

```yaml
# gitlab-runner-service-account.yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: gitlab-runner
  namespace: gitlab-runner
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: gitlab-runner
  namespace: gitlab-runner
rules:
- apiGroups: [""]
  resources: ["pods", "pods/exec", "pods/log", "pods/attach"]
  verbs: ["create", "get", "list", "watch", "update", "patch", "delete"]
- apiGroups: [""]
  resources: ["secrets"]
  verbs: ["create", "get", "list", "watch", "update", "patch", "delete"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: gitlab-runner
  namespace: gitlab-runner
subjects:
- kind: ServiceAccount
  name: gitlab-runner
  namespace: gitlab-runner
roleRef:
  kind: Role
  name: gitlab-runner
  apiGroup: rbac.authorization.k8s.io
```

应用服务账户配置：

```bash
kubectl apply -f gitlab-runner-service-account.yaml
```

### 3.2 创建 ConfigMap

```yaml
# gitlab-runner-configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: gitlab-runner-config
  namespace: gitlab-runner
data:
  config.toml: |
    concurrent = 3
    check_interval = 0
    [session_server]
      session_timeout = 1800
    [[runners]]
      name = "k8s-gitlab-runner"
      url = "https://gitlab.example.com"  # 替换为您的 GitLab URL
      token = ""  # 注册后自动填充
      executor = "kubernetes"
      [runners.cache]
        Type = "s3"
        Path = "gitlab-runner"
        Shared = true
      [runners.kubernetes]
        namespace = "gitlab-runner"
        image = "ubuntu:20.04"
        security_context = { privileged = true }
        resources = {
          requests = { cpu = "500m", memory = "1Gi" },
          limits = { cpu = "1", memory = "2Gi" }
        }
        service_account = "gitlab-runner"
        image_pull_policy = "IfNotPresent"
```

应用 ConfigMap：

```bash
kubectl apply -f gitlab-runner-configmap.yaml
```

### 3.3 创建 Deployment

```yaml
# gitlab-runner-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: gitlab-runner
  namespace: gitlab-runner
spec:
  replicas: 1
  selector:
    matchLabels:
      app: gitlab-runner
  template:
    metadata:
      labels:
        app: gitlab-runner
    spec:
      serviceAccountName: gitlab-runner
      containers:
      - name: gitlab-runner
        image: gitlab/gitlab-runner:alpine
        imagePullPolicy: IfNotPresent
        command: ["/bin/bash"]
        args: ["-c", "gitlab-runner register \
          --non-interactive \
          --url https://gitlab.example.com \
          --registration-token YOUR_REGISTRATION_TOKEN \
          --executor kubernetes \
          --kubernetes-namespace gitlab-runner \
          --kubernetes-privileged \
          --kubernetes-image ubuntu:20.04 \
          --kubernetes-service-account gitlab-runner \
          --tag-list k8s-runner,docker-executor \
          --name k8s-gitlab-runner \
          --locked=false \
          --run-untagged=true \
          && gitlab-runner run"]
        env:
        - name: CI_SERVER_URL
          value: "https://gitlab.example.com"
        volumeMounts:
        - name: runner-config
          mountPath: /etc/gitlab-runner
      volumes:
      - name: runner-config
        configMap:
          name: gitlab-runner-config
```

**注意**：请将 `YOUR_REGISTRATION_TOKEN` 替换为之前复制的注册令牌。

应用 Deployment：

```bash
kubectl apply -f gitlab-runner-deployment.yaml
```

## 4. 验证 Runner 注册

### 4.1 查看 Runner Pod 状态

```bash
kubectl get pods -n gitlab-runner
```

### 4.2 查看 Runner 日志

```bash
kubectl logs -f -n gitlab-runner deployment/gitlab-runner
```

### 4.3 在 GitLab 中验证

返回 GitLab 项目页面：
- 导航至 **Settings** > **CI/CD** > **Runners**
- 在 **Available specific runners** 部分查看是否显示新注册的 Runner
- 确认 Runner 状态为 **online**

## 5. 配置 Runner 高级选项

### 5.1 调整资源限制

根据实际工作负载需求，调整 Kubernetes 资源限制：

```yaml
# 在 values.yaml 或 YAML 配置中修改
resources:
  limits:
    memory: 4Gi  # 增加内存限制
    cpu: 2  # 增加 CPU 限制
  requests:
    memory: 2Gi  # 增加内存请求
    cpu: 1  # 增加 CPU 请求
```

### 5.2 配置缓存

为了提高构建速度，可以配置缓存功能：

```yaml
# 在 values.yaml 中添加
cache:
  type: s3
  s3:
    serverAddress: minio.example.com
    bucketName: gitlab-runner-cache
    bucketLocation: us-east-1
    insecure: false
  shared: true  # 所有 Runner 共享缓存
```

### 5.3 配置镜像拉取密钥

如果需要从私有镜像仓库拉取镜像，配置镜像拉取密钥：

```yaml
# 在 values.yaml 中添加
kubernetes:
  imagePullSecrets:
    - name: regcred
```

创建镜像拉取密钥：

```bash
kubectl create secret docker-registry regcred \
  --docker-server=registry.example.com \
  --docker-username=username \
  --docker-password=password \
  --docker-email=email@example.com \
  -n gitlab-runner
```

## 6. 常见问题排查

### 6.1 Runner 注册失败

- 检查注册令牌是否正确
- 验证 GitLab URL 是否可从 Kubernetes 集群访问
- 查看 Runner Pod 日志以获取详细错误信息：
  ```bash
  kubectl logs -f -n gitlab-runner deployment/gitlab-runner
  ```

### 6.2 Runner 无法连接到 GitLab

- 检查网络连接和防火墙规则
- 确保 GitLab URL 配置正确
- 验证 Runner 令牌是否有效（在 GitLab UI 中查看）

### 6.3 构建任务失败

- 检查 Runner 资源限制是否足够
- 验证构建容器的安全上下文设置
- 查看 CI/CD 作业日志以获取详细错误信息

## 7. 最佳实践

1. **资源规划**：根据实际构建需求合理配置 Runner 资源限制
2. **并发控制**：根据集群容量设置适当的 Runner 并发数
3. **标签管理**：为 Runner 设置有意义的标签，方便在 `.gitlab-ci.yml` 中指定
4. **权限最小化**：配置适当的 RBAC 权限，遵循最小权限原则
5. **定期更新**：及时更新 GitLab Runner 镜像到最新版本以获取安全补丁和新功能
6. **监控**：设置监控来跟踪 Runner 性能和健康状态

## 8. 后续维护

### 8.1 更新 Runner 配置

如需修改 Runner 配置，可以更新 ConfigMap 或 values.yaml 文件，然后应用更改：

```bash
# 使用 Helm 更新
helm upgrade gitlab-runner gitlab/gitlab-runner \
  --namespace gitlab-runner \
  --values values.yaml

# 或使用 kubectl 更新
kubectl apply -f gitlab-runner-configmap.yaml
```

### 8.2 扩展 Runner 数量

如需增加 Runner 数量以处理更多并发作业：

```bash
# 使用 Helm 更新
helm upgrade gitlab-runner gitlab/gitlab-runner \
  --namespace gitlab-runner \
  --set replicaCount=3

# 或直接使用 kubectl
kubectl scale deployment gitlab-runner --replicas=3 -n gitlab-runner
```

---

本指南提供了在 Kubernetes 环境下注册和配置 GitLab Runner 的完整步骤。根据您的具体环境需求，可以调整相应的配置参数以获得最佳性能和可靠性。