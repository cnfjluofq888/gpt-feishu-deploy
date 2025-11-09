# 上传 OSS 提示词

## 任务目标
将本地图片文件上传到对象存储服务（OSS），并返回可访问的 CDN 链接，用于文章中的图片引用。

## 支持的 OSS 服务
- 阿里云 OSS
- 腾讯云 COS
- 七牛云 Kodo
- AWS S3
- 其他兼容 S3 协议的服务

## 前置配置

### 方式 1：使用阿里云 OSS

1. **获取凭证**
   - 登录阿里云控制台：https://oss.console.aliyun.com/
   - 创建 Bucket（建议公共读）
   - 获取 AccessKey ID 和 AccessKey Secret
   - 获取 Bucket 名称和 Endpoint

2. **配置环境变量**
   ```bash
   export OSS_ACCESS_KEY_ID="你的AccessKey ID"
   export OSS_ACCESS_KEY_SECRET="你的AccessKey Secret"
   export OSS_BUCKET="你的Bucket名称"
   export OSS_REGION="oss-cn-hangzhou"  # 根据实际区域修改
   export OSS_ENDPOINT="oss-cn-hangzhou.aliyuncs.com"
   ```

3. **安装 OSS SDK**
   ```bash
   npm install ali-oss
   ```

### 方式 2：使用腾讯云 COS

1. **获取凭证**
   - 登录腾讯云控制台：https://console.cloud.tencent.com/cos
   - 创建存储桶
   - 获取 SecretId 和 SecretKey
   - 获取存储桶名称和地域

2. **配置环境变量**
   ```bash
   export COS_SECRET_ID="你的SecretId"
   export COS_SECRET_KEY="你的SecretKey"
   export COS_BUCKET="你的存储桶名称"
   export COS_REGION="ap-guangzhou"  # 根据实际区域修改
   ```

3. **安装 COS SDK**
   ```bash
   npm install cos-nodejs-sdk-v5
   ```

### 方式 3：使用七牛云

1. **获取凭证**
   - 登录七牛云控制台：https://portal.qiniu.com/
   - 创建存储空间
   - 获取 AccessKey 和 SecretKey
   - 获取存储空间名称和 CDN 域名

2. **配置环境变量**
   ```bash
   export QINIU_ACCESS_KEY="你的AccessKey"
   export QINIU_SECRET_KEY="你的SecretKey"
   export QINIU_BUCKET="你的存储空间名称"
   export QINIU_DOMAIN="你的CDN域名"
   ```

3. **安装七牛 SDK**
   ```bash
   npm install qiniu
   ```

## 执行步骤

### 第一步：检测 OSS 配置
1. 检查环境变量是否已配置
2. 判断使用哪种 OSS 服务
3. 验证凭证是否有效

### 第二步：准备上传文件
1. **确认文件信息**
   - 文件路径
   - 文件类型（jpg, png, gif, webp 等）
   - 文件大小

2. **生成文件名**
   - 格式：`{日期}/{随机字符串}.{扩展名}`
   - 示例：`2025/11/09/abc123def456.png`
   - 避免文件名冲突

3. **文件校验**
   - 检查文件是否存在
   - 检查文件大小（建议不超过 5MB）
   - 检查文件类型是否支持

### 第三步：上传文件

#### 阿里云 OSS 上传代码

```javascript
const OSS = require('ali-oss');
const path = require('path');

async function uploadToAliyunOSS(localFilePath) {
    const client = new OSS({
        region: process.env.OSS_REGION,
        accessKeyId: process.env.OSS_ACCESS_KEY_ID,
        accessKeySecret: process.env.OSS_ACCESS_KEY_SECRET,
        bucket: process.env.OSS_BUCKET
    });

    // 生成远程文件路径
    const date = new Date();
    const dateStr = `${date.getFullYear()}/${String(date.getMonth() + 1).padStart(2, '0')}/${String(date.getDate()).padStart(2, '0')}`;
    const randomStr = Math.random().toString(36).substring(2, 15);
    const ext = path.extname(localFilePath);
    const remotePath = `${dateStr}/${randomStr}${ext}`;

    try {
        // 上传文件
        const result = await client.put(remotePath, localFilePath);

        // 返回 CDN 链接
        const cdnUrl = `https://${process.env.OSS_BUCKET}.${process.env.OSS_ENDPOINT}/${remotePath}`;

        return {
            success: true,
            url: cdnUrl,
            path: remotePath
        };
    } catch (error) {
        return {
            success: false,
            error: error.message
        };
    }
}
```

#### 腾讯云 COS 上传代码

```javascript
const COS = require('cos-nodejs-sdk-v5');
const fs = require('fs');
const path = require('path');

async function uploadToTencentCOS(localFilePath) {
    const cos = new COS({
        SecretId: process.env.COS_SECRET_ID,
        SecretKey: process.env.COS_SECRET_KEY
    });

    // 生成远程文件路径
    const date = new Date();
    const dateStr = `${date.getFullYear()}/${String(date.getMonth() + 1).padStart(2, '0')}/${String(date.getDate()).padStart(2, '0')}`;
    const randomStr = Math.random().toString(36).substring(2, 15);
    const ext = path.extname(localFilePath);
    const remotePath = `${dateStr}/${randomStr}${ext}`;

    return new Promise((resolve, reject) => {
        cos.putObject({
            Bucket: process.env.COS_BUCKET,
            Region: process.env.COS_REGION,
            Key: remotePath,
            Body: fs.createReadStream(localFilePath)
        }, (err, data) => {
            if (err) {
                resolve({
                    success: false,
                    error: err.message
                });
            } else {
                const cdnUrl = `https://${data.Location}`;
                resolve({
                    success: true,
                    url: cdnUrl,
                    path: remotePath
                });
            }
        });
    });
}
```

#### 七牛云上传代码

```javascript
const qiniu = require('qiniu');
const path = require('path');

async function uploadToQiniu(localFilePath) {
    const mac = new qiniu.auth.digest.Mac(
        process.env.QINIU_ACCESS_KEY,
        process.env.QINIU_SECRET_KEY
    );

    const options = {
        scope: process.env.QINIU_BUCKET
    };

    const putPolicy = new qiniu.rs.PutPolicy(options);
    const uploadToken = putPolicy.uploadToken(mac);

    const config = new qiniu.conf.Config();
    const formUploader = new qiniu.form_up.FormUploader(config);
    const putExtra = new qiniu.form_up.PutExtra();

    // 生成远程文件名
    const date = new Date();
    const dateStr = `${date.getFullYear()}/${String(date.getMonth() + 1).padStart(2, '0')}/${String(date.getDate()).padStart(2, '0')}`;
    const randomStr = Math.random().toString(36).substring(2, 15);
    const ext = path.extname(localFilePath);
    const remotePath = `${dateStr}/${randomStr}${ext}`;

    return new Promise((resolve, reject) => {
        formUploader.putFile(uploadToken, remotePath, localFilePath, putExtra, (err, body, info) => {
            if (err) {
                resolve({
                    success: false,
                    error: err.message
                });
            } else if (info.statusCode === 200) {
                const cdnUrl = `https://${process.env.QINIU_DOMAIN}/${remotePath}`;
                resolve({
                    success: true,
                    url: cdnUrl,
                    path: remotePath
                });
            } else {
                resolve({
                    success: false,
                    error: `上传失败，状态码：${info.statusCode}`
                });
            }
        });
    });
}
```

### 第四步：返回结果
上传成功后，返回以下信息：

```json
{
  "success": true,
  "url": "https://your-bucket.oss-cn-hangzhou.aliyuncs.com/2025/11/09/abc123.png",
  "path": "2025/11/09/abc123.png",
  "markdown": "![图片描述](https://your-bucket.oss-cn-hangzhou.aliyuncs.com/2025/11/09/abc123.png)"
}
```

### 第五步：替换文章中的图片链接（可选）
如果需要自动替换文章中的本地图片链接：

1. **查找本地图片引用**
   ```markdown
   ![描述](images/local-image.png)
   或
   ![描述](./local-image.png)
   ```

2. **上传图片**
   - 逐个上传找到的本地图片

3. **替换链接**
   ```markdown
   ![描述](https://cdn.example.com/2025/11/09/abc123.png)
   ```

4. **保存文件**
   - 更新后的文章内容写回文件

## 使用方式

### 方式 1：单个图片上传
```
请将图片 {图片路径} 上传到 OSS，并返回链接
```

### 方式 2：批量上传
```
请将 images 文件夹中的所有图片上传到 OSS，并返回链接列表
```

### 方式 3：上传并替换
```
请读取"上传oss提示词.md"，将当前文章中的所有本地图片上传到 OSS，并替换文章中的图片链接
```

### 方式 4：指定图片上传并插入
```
将图片 {图片路径} 上传到 OSS，并在当前光标位置插入 Markdown 图片引用
```

## 输出格式

### 单个图片上传成功
```markdown
✅ 图片上传成功！

- **本地路径**：`images/example.png`
- **远程路径**：`2025/11/09/abc123.png`
- **CDN 链接**：https://your-cdn.com/2025/11/09/abc123.png

**Markdown 引用**：
![图片描述](https://your-cdn.com/2025/11/09/abc123.png)
```

### 批量上传成功
```markdown
✅ 批量上传完成！共上传 {数量} 张图片

| 序号 | 本地文件 | CDN 链接 |
|------|----------|----------|
| 1 | images/img1.png | https://cdn.com/xxx/img1.png |
| 2 | images/img2.png | https://cdn.com/xxx/img2.png |
| 3 | images/img3.jpg | https://cdn.com/xxx/img3.jpg |

**Markdown 引用**（已复制到剪贴板）：
![图片1](https://cdn.com/xxx/img1.png)
![图片2](https://cdn.com/xxx/img2.png)
![图片3](https://cdn.com/xxx/img3.jpg)
```

### 上传失败
```markdown
❌ 图片上传失败

- **文件**：`images/example.png`
- **错误原因**：{错误信息}

**排查建议**：
1. 检查 OSS 配置是否正确
2. 检查网络连接
3. 检查文件是否存在
4. 检查权限设置
```

## 高级功能

### 1. 图片压缩（可选）
上传前自动压缩图片，减少存储和流量成本：

```javascript
const sharp = require('sharp');

async function compressImage(inputPath, outputPath) {
    await sharp(inputPath)
        .resize(1920, null, { // 宽度限制为 1920px，高度自适应
            withoutEnlargement: true // 不放大小图
        })
        .jpeg({ quality: 85 }) // JPEG 质量 85%
        .png({ compressionLevel: 8 }) // PNG 压缩级别
        .toFile(outputPath);
}
```

### 2. 图片格式转换（可选）
自动转换为 WebP 格式，进一步减小文件大小：

```javascript
await sharp(inputPath)
    .webp({ quality: 80 })
    .toFile(outputPath);
```

### 3. 添加水印（可选）
为图片添加水印：

```javascript
await sharp(inputPath)
    .composite([{
        input: 'watermark.png',
        gravity: 'southeast' // 右下角
    }])
    .toFile(outputPath);
```

### 4. 上传进度显示
对于大文件，显示上传进度：

```javascript
const result = await client.put(remotePath, localFilePath, {
    progress: (p) => {
        console.log(`上传进度：${(p * 100).toFixed(2)}%`);
    }
});
```

## 注意事项

1. **安全性**
   - 不要将 AccessKey 直接写在代码中
   - 使用环境变量存储敏感信息
   - 建议为 OSS 创建专用的子账号，并分配最小权限

2. **成本控制**
   - 开启图片压缩，减少存储成本
   - 配置生命周期规则，自动删除过期文件
   - 使用 CDN 加速，减少流量成本

3. **文件管理**
   - 使用日期分类存储：`YYYY/MM/DD/filename.ext`
   - 文件名使用随机字符串，避免冲突
   - 定期清理无用文件

4. **兼容性**
   - 确保上传的图片格式被目标平台支持
   - 注意图片大小限制（公众号单张图片不超过 2MB）

5. **备份**
   - 重要图片建议本地保留备份
   - 可以配置 OSS 跨区域复制

## 故障排查

### 问题 1：上传失败，提示认证错误
**解决方案**：
- 检查 AccessKey 和 SecretKey 是否正确
- 检查是否过期
- 检查权限设置

### 问题 2：上传成功但无法访问
**解决方案**：
- 检查 Bucket 权限是否为公共读
- 检查防盗链设置
- 检查 CDN 配置

### 问题 3：上传速度慢
**解决方案**：
- 选择距离较近的 OSS 区域
- 开启断点续传
- 压缩图片后再上传

### 问题 4：链接失效
**解决方案**：
- 检查文件是否被删除
- 检查生命周期规则
- 检查域名解析

## 配置示例

完整的 `.env` 配置文件示例：

```bash
# 阿里云 OSS 配置
OSS_ACCESS_KEY_ID=LTAI5txxxxxxxxxxxxx
OSS_ACCESS_KEY_SECRET=xxxxxxxxxxxxxxxxxxxxxx
OSS_BUCKET=my-blog-images
OSS_REGION=oss-cn-hangzhou
OSS_ENDPOINT=oss-cn-hangzhou.aliyuncs.com

# 腾讯云 COS 配置（可选）
COS_SECRET_ID=AKIDxxxxxxxxxxxxx
COS_SECRET_KEY=xxxxxxxxxxxxxxxxxxxxxx
COS_BUCKET=my-blog-1234567890
COS_REGION=ap-guangzhou

# 七牛云配置（可选）
QINIU_ACCESS_KEY=xxxxxxxxxxxxxxxxxxxxxx
QINIU_SECRET_KEY=xxxxxxxxxxxxxxxxxxxxxx
QINIU_BUCKET=my-images
QINIU_DOMAIN=cdn.example.com
```

---

**快速开始**：
1. 选择一个 OSS 服务提供商
2. 配置环境变量
3. 安装对应的 SDK
4. 调用上传功能

**如需帮助**，请参考各平台官方文档：
- [阿里云 OSS 文档](https://help.aliyun.com/product/31815.html)
- [腾讯云 COS 文档](https://cloud.tencent.com/document/product/436)
- [七牛云文档](https://developer.qiniu.com/kodo)
