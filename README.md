# roctype

**RocType** (`com.roc.type`) — Private Multilingual Voice Keyboard, Live AI Rewrite Studio & 209+ Language Translator built with Flutter (iOS + Android).

## Large Offline Model Asset
The 131 MB bundled Malayalam ONNX model (`assets/models/indicconformer_ml.int8.onnx`) is excluded from Git due to GitHub's 100 MB file size limit. Download it before building release binaries:

```bash
curl -L -o assets/models/indicconformer_ml.int8.onnx \
  https://huggingface.co/akm9191/sherpa-onnx-indicconformer-ml-int8/resolve/main/model.int8.onnx
```
