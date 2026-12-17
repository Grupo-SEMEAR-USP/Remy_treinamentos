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

# Define o usuário padrão
USER $USERNAME

RUN echo "source /opt/ros/jazzy/setup.bash" >> /etc/bash.bashrc

CMD ["/bin/bash"]
