FROM ros:jazzy

ARG USERNAME=training
ARG USER_UID=1000
ARG USER_GID=$USER_UID

ENV DEBIAN_FRONTEND=noninteractive

# Instalação das dependências
RUN apt-get update && apt-get install -y \
        # Ferramentas de desenvolvimento
        python3-pip \
        python3-dev \
        git \
        wget \
        curl \
        nano \
        mesa-utils \
        libgl1-mesa-dri \
        # Bibliotecas Python
        python3-numpy \
        python3-scipy \
        python3-matplotlib \
        python3-opencv \
        python3-transforms3d \
        python3-venv \
        # Ferramentas ROS 2
        ros-jazzy-rviz2 \
        ros-jazzy-topic-tools \
        ros-jazzy-tf2-tools \
        ros-jazzy-plotjuggler-ros \
        ros-jazzy-rqt-common-plugins \
        # Descrição do robô
        ros-jazzy-xacro \
        ros-jazzy-robot-state-publisher \
        ros-jazzy-joint-state-publisher \
        ros-jazzy-joint-state-publisher-gui \
        # Simulação
        ros-jazzy-ros-gz \
        ros-jazzy-gz-ros2-control \
        # Controle
        ros-jazzy-ros2-control \
        ros-jazzy-ros2-controllers \
        ros-jazzy-controller-manager \
        # Navegação e SLAM
        ros-jazzy-navigation2 \
        ros-jazzy-nav2-bringup \
        ros-jazzy-nav2-simple-commander \
        ros-jazzy-slam-toolbox \
        ros-jazzy-robot-localization \
        ros-jazzy-tf2-geometry-msgs \
        ros-jazzy-tf-transformations \
        ros-jazzy-laser-filters \
        # Teleoperação
        ros-jazzy-teleop-twist-keyboard \
        ros-jazzy-rqt-robot-steering \
        # Manipulação
        ros-jazzy-moveit \
        ros-jazzy-moveit-py \
        # Visão computacional
        ros-jazzy-cv-bridge \
        ros-jazzy-image-transport \
        ros-jazzy-image-transport-plugins \
        ros-jazzy-image-pipeline \
        ros-jazzy-vision-msgs \
        ros-jazzy-rqt-image-view \
    && rm -rf /var/lib/apt/lists/*

# Criação do usuário
RUN if id ubuntu >/dev/null 2>&1 && \
        [ "$(id -u ubuntu)" = "$USER_UID" ]; then \
        userdel -r ubuntu; \
    fi \
    && if ! getent group "$USER_GID" >/dev/null; then \
        groupadd --gid "$USER_GID" "$USERNAME"; \
    fi \
    && useradd --uid "$USER_UID" --gid "$USER_GID" \
        -m -s /bin/bash "$USERNAME"

# Configuração do workspace
WORKDIR /ros2_ws

RUN mkdir -p /ros2_ws/src \
    && chown -R "$USER_UID:$USER_GID" /ros2_ws

# Configuração do ROS 2
RUN echo "source /opt/ros/jazzy/setup.bash" >> /etc/bash.bashrc

# Ambiente Python para visão computacional e IA
RUN python3 -m venv --system-site-packages /opt/venv

ENV PATH="/opt/venv/bin:$PATH"

# Instalação do PyTorch (CPU)
RUN pip install torch torchvision \
    --index-url https://download.pytorch.org/whl/cpu

# Instalação do YOLO
RUN pip install "numpy<2" "opencv-python<4.12" ultralytics

# Define o usuário padrão
USER $USERNAME

RUN echo "source /opt/ros/jazzy/setup.bash" >> /etc/bash.bashrc

CMD ["/bin/bash"]
