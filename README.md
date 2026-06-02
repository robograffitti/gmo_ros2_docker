# gmo_ros2_docker

Jetson Orin / L4T R36.4.x 向けの ROS 2 Humble 開発用ワークスペースです。

このディレクトリをそのまま ROS 2 ワークスペースとして使います。`src` にパッケージを置き、`build`、`install`、`log` はホスト側に残るため、コンテナを作り直しても成果物は消えません。

## ディレクトリ構成

```text
gmo_ros2_docker/
├── src/
│   └── gmo_ros2_config/
├── build/
├── install/
├── log/
└── docker/
	├── Dockerfile
	├── compose.yaml
	├── bashrc
	├── bash_profile
	└── entrypoint.sh
```

## 使い方

イメージをビルドします。

```bash
docker compose -f docker/compose.yaml build
```

開発用コンテナを起動します。

```bash
xhost +si:localuser:$(id -un)
docker compose -f docker/compose.yaml up -d
```

GLIM の viewer を表示するため、起動前にホスト側で X11 へのローカル接続を許可しています。セッションを閉じた後に戻したい場合は `xhost -si:localuser:$(id -un)` を実行してください。

VS Code Remote や SSH から起動していて Jetson 本体の画面に viewer を出したい場合は、`docker compose up` の前に `export DISPLAY=:0` を実行してください。リモート X11 転送を使う場合は、現在の `DISPLAY` と `~/.Xauthority` がそのまま container に渡されます。

この構成では `ROS_DOMAIN_ID=1` を既定値にしています。別の値を使いたい場合だけ、起動前に `ROS_DOMAIN_ID=<value>` を指定してください。

コンテナに入ります。

```bash
docker compose -f docker/compose.yaml exec ros2 bash
```

`bashrc` で `/opt/ros/humble/setup.bash` と `install/setup.bash` を自動で読み込むので、毎回 `source` は不要です。

## ビルド

```bash
colcon build --symlink-install
```

`src` にある ROS 2 パッケージがビルドされ、成果物はこのディレクトリの `build`、`install`、`log` に出力されます。

## 設定パッケージ

`src/gmo_ros2_config` に DDS と GLIM の設定をまとめています。まずイメージを再ビルドし、その後にパッケージをビルドしてください。

```bash
docker compose -f docker/compose.yaml build ros2
docker compose -f docker/compose.yaml up -d --force-recreate
docker compose -f docker/compose.yaml exec ros2 bash
colcon build --packages-select gmo_ros2_config --symlink-install
```

以後はコンテナへ入り直すたびに `install/setup.bash` が自動で読み込まれ、`RMW_IMPLEMENTATION=rmw_cyclonedds_cpp` と `CYCLONEDDS_URI=file:///.../cyclonedds.xml` が有効になります。あわせて `GMO_ROS2_CONFIG_DIR`、`GMO_ROS2_DDS_CONFIG_DIR`、`GMO_ROS2_GLIM_CONFIG_DIR` も設定されます。DDS 設定ファイルは `src/gmo_ros2_config/config/dds/cyclonedds.xml` です。

現在の `cyclonedds.xml` は、同一 LAN 上の外部 PC と通信する前提で、multicast を discovery のみに使う設定にしています。LAN 側で multicast discovery が通らない場合は、XML 内の `Peers` 例を使って外部 PC の IP を追加してください。

## 補足

- Docker の既定 runtime が `nvidia` になっている前提です。
- ホストの UID/GID が `1000:1000` でない場合は、`LOCAL_USER`、`LOCAL_UID`、`LOCAL_GID` を指定して `docker compose build` してください。

## GLIM

この image には [GLIM](https://github.com/koide3/glim) の Ubuntu package を追加しています。build 後に以下で存在を確認できます。

```bash
docker compose -f docker/compose.yaml exec ros2 bash -lc 'ros2 pkg prefix glim_ros'
```

GLIM の設定一式は `src/gmo_ros2_config/config/glim` に置いてあります。必要に応じて `config_ros.json` などを直接編集してください。

```bash
docker compose -f docker/compose.yaml exec ros2 bash -lc 'ls /workspaces/gmo_ros2_docker/src/gmo_ros2_config/config/glim'
```

現在の `config_ros.json` は記事の構成に合わせて `acc_scale=9.81`、`imu_topic=/livox/imu`、`points_topic=/livox/lidar` を設定済みです。変更する場合は次を編集してください。

```bash
docker compose -f docker/compose.yaml exec ros2 bash -lc 'sed -n "1,220p" /workspaces/gmo_ros2_docker/src/gmo_ros2_config/config/glim/config_ros.json'
```

GLIM を起動するには次を実行します。

```bash
docker compose -f docker/compose.yaml exec ros2 bash -lc 'ros2 run glim_ros glim_rosnode --ros-args -p config_path:=${GMO_ROS2_GLIM_CONFIG_DIR:-/workspaces/gmo_ros2_docker/src/gmo_ros2_config/config/glim}'
```

同一マシン内の DDS 転送負荷を下げたい場合は、記事どおり component container 上で `livox_ros_driver2` と `glim_ros` を同居させる運用も可能です。