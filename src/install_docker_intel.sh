#!/bin/bash

# SISSO 安装脚本 - 使用 Docker 中的 Intel oneAPI HPC Kit
# 将本地 /Users/junyanzeng/Documents/projects 挂载到容器的 ~/projects

echo "开始使用 Docker 编译 SISSO (Intel oneAPI HPC Kit)..."

# 检查 Docker 是否运行
if ! docker info > /dev/null 2>&1; then
    echo "错误: Docker 守护进程未运行。请启动 Docker Desktop。"
    exit 1
fi

# 清理之前的编译文件
echo "清理之前的编译文件..."
rm -f *.o *.mod

# 使用 Intel oneAPI HPC Kit 镜像
DOCKER_IMAGE="intel/oneapi-hpckit:latest"

echo "使用 Docker 镜像: $DOCKER_IMAGE"
echo "挂载本地目录: /Users/junyanzeng/Documents/projects -> ~/projects"

# 在 Docker 容器中编译
echo "在 Docker 容器中编译 SISSO..."
EXEC_FILE="SISSO.bin"
docker run --rm \
    -v /Users/junyanzeng/Documents/projects:/home/intel/projects \
    -w /home/intel/projects/SISSO/SISSO/src \
    $DOCKER_IMAGE \
    bash -c "
        echo '设置 Intel oneAPI 环境...' && \
        source /opt/intel/oneapi/setvars.sh --force && \
        echo 'Intel 环境已设置' && \
        echo '开始编译 SISSO...' && \
        mpiifx -fp-model precise var_global.f90 libsisso.f90 DI.f90 FC.f90 FCse.f90 SISSO.f90 -o $EXEC_FILE && \
        echo '编译完成！' && \
        ls -la $EXEC_FILE
    "

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 编译成功！"
    echo "可执行文件位置: /Users/junyanzeng/Documents/projects/SISSO/SISSO/src/$EXEC_FILE"
    echo ""
    echo "使用方法:"
    echo "  # 在本地运行（需要 Intel MPI 环境）"
    echo "  cd /Users/junyanzeng/Documents/projects/SISSO/SISSO/src"
    echo "  mpirun -np <进程数> ./$EXEC_FILE"
    echo ""
    echo "  # 或在 Docker 中运行"
    echo "  docker run --rm -v /Users/junyanzeng/Documents/projects:/home/intel/projects -w /home/intel/projects/SISSO/SISSO/src intel/oneapi-hpckit:latest bash -c 'source /opt/intel/oneapi/setvars.sh && mpirun -np <进程数> ./$EXEC_FILE'"
else
    echo "❌ 编译失败"
    exit 1
fi
