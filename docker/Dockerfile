FROM nvcr.io/nvidia/l4t-jetpack:r36.4.0

ARG USERNAME=unitree
ARG USER_UID=1000
ARG USER_GID=1000

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
ENV ROS_DISTRO=humble
ENV ROS_WS=/workspaces/gmo_ros2_docker

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        locales \
        ca-certificates \
        curl \
        gnupg2 \
        lsb-release \
        sudo \
        git \
        bash-completion \
        build-essential \
        cmake \
        libboost-all-dev \
        libglfw3-dev \
        libmetis-dev \
        linuxptp \
        chrony \
        python3-argcomplete \
    && locale-gen en_US en_US.UTF-8 \
    && update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 \
    && curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
        | gpg --dearmor -o /usr/share/keyrings/ros-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" \
        > /etc/apt/sources.list.d/ros2.list \
    && curl -fsSL https://koide3.github.io/ppa/setup_ppa.sh | bash \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        libiridescence-dev \
        ros-humble-glim-ros-cuda12.6 \
        ros-humble-ros-base \
        ros-humble-rmw-cyclonedds-cpp \
        python3-colcon-common-extensions \
        python3-vcstool \
        python3-rosdep2 \
    && ldconfig \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash ${USERNAME} \
    && usermod -aG sudo ${USERNAME} \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

COPY bashrc /home/${USERNAME}/.bashrc
COPY bash_profile /home/${USERNAME}/.bash_profile
COPY entrypoint.sh /usr/local/bin/ros2-workspace-entrypoint

RUN chmod +x /usr/local/bin/ros2-workspace-entrypoint \
    && chown ${USERNAME}:${USERNAME} /home/${USERNAME}/.bashrc /home/${USERNAME}/.bash_profile \
    && mkdir -p ${ROS_WS}/src ${ROS_WS}/build ${ROS_WS}/install ${ROS_WS}/log \
    && chown -R ${USERNAME}:${USERNAME} ${ROS_WS}

USER ${USERNAME}
WORKDIR ${ROS_WS}

ENTRYPOINT ["/usr/local/bin/ros2-workspace-entrypoint"]
CMD ["sleep", "infinity"]