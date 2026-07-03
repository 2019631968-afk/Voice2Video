# Voice2Video AI Service

Voice2Video 的本地 AI 配音服务。服务仅监听本机地址，不会上传文案或参考音频。

## 启动

```bash
./scripts/setup.sh
./scripts/start.sh
```

启动后可访问：

```text
http://127.0.0.1:8765/health
http://127.0.0.1:8765/runtime
http://127.0.0.1:8765/voices
```

模型和声音档案保存在：

```text
~/Library/Application Support/Voice2VideoAI/
```

## 配音接口

提交文字：

```text
POST /synthesize
{"text":"需要合成的中文文案"}
```

查询任务和试听：

```text
GET /jobs/{任务编号}
GET /jobs/{任务编号}/audio
```

服务一次只执行一个配音任务，其余任务自动排队，避免 8GB 内存设备同时加载多个模型。
