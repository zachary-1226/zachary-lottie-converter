# 1. 选择适合当前老版本依赖库的轻量级基础镜像（基于依赖版本判断，推荐使用 Python 3.8）
FROM python:3.8-slim

# 2. 设置全局工作目录
WORKDIR /app

# 3. 安装必要的系统级依赖
# 由于依赖中包含 CairoSVG，必须在系统级安装 cairo 相关的 C 语言库，同时提供编译相关的 build-essential
RUN apt-get update && apt-get install -y --no-install-recommends \
    libcairo2 \
    libcairo2-dev \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# 4. 将当前目录下的所有文件（包括 .git 历史记录文件夹）拷贝到工作目录
COPY . /app/

# 5. 安装 Python 依赖包，并清理 pip 缓存以减小镜像体积
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# 6. 暴露服务端口（FastAPI/Uvicorn 默认端口为 8000）
EXPOSE 8000

# 7. 设置容器启动时执行的默认命令
# 源码 src/lottie_converter_server.py 中已经写死了 host="0.0.0.0" 绑定逻辑，可直接启动
CMD ["python", "src/lottie_converter_server.py"]
