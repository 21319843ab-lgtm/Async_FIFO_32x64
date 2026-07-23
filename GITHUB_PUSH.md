# GitHub Push Guide

Recommended repository name: `async-fifo-32x64`

```bash
cd async_fifo_32x64
make clean
git init
git add .
git commit -m "Initial commit: 32x64 asynchronous FIFO"
git branch -M main
git remote add origin https://github.com/<YOUR_USERNAME>/async-fifo-32x64.git
git push -u origin main
```

Before pushing:

```bash
make regression
make lint
```
