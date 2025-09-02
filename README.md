# stremio-vaapi-wsl2

Tested on Ubuntu 24.04 WSL2

IP: 172.21.200.152
````
ip a |grep eth0
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc mq state UP group default qlen 1000
    inet 172.21.200.152/20 brd 172.21.207.255 scope global eth0

````
Run this project:
````
cd /opt
git clone https://github.com/primoitt83/stremio-vaapi-wsl2.git
cd stremio-vaapi-wsl2
docker-compose up -d
````

Check vaapi support:

````
cd /opt/stremio-vaapi-wsl2
docker-compose logs -f --tail=100 |grep vaapi
stremio  | hls-converter - Testing video hw accel for profile: vaapi-renderD128
stremio  | -> GET /hlsv2/11470-vaapi-renderD128-video-hevc.mkv/video0.m3u8?mediaURL=http%3A%2F%2F127.0.0.1%3A11470%2Fsamples%2Fhevc.mkv&profile=vaapi-renderD128&maxWidth=1200 
stremio  | -> GET /hlsv2/11470-vaapi-renderD128-video-hevc.mkv/destroy 
stremio  | hls-converter 11470-vaapi-renderD128-video-hevc.mkv has been requested to be destroyed
stremio  | hls-converter 11470-vaapi-renderD128-video-hevc.mkv destoyed
stremio  | hls-converter - Tests passed for [video] hw accel profile: vaapi-renderD128
stremio  | hls-converter - All tests passed for hw accel profile: vaapi-renderD128
stremio  | hls-converter - Tests for hardware accelerated transcoding finished, supported acceleration profiles: vaapi-renderD128
stremio  | hls-converter 11470-vaapi-renderD128-video-hevc.mkv is inactive, destroying it
stremio  | hls-converter 11470-vaapi-renderD128-video-hevc.mkv destoyed
stremio  | hls-converter - Initiating tests for hardware accelerated transcoding support, possible options: qsv-linux,nvenc-linux,vaapi-renderD128
stremio  | hls-converter - Testing video hw accel for profile: vaapi-renderD128
stremio  | -> GET /hlsv2/11470-vaapi-renderD128-video-hevc.mkv/video0.m3u8?mediaURL=http%3A%2F%2F127.0.0.1%3A11470%2Fsamples%2Fhevc.mkv&profile=vaapi-renderD128&maxWidth=1200 
stremio  | -> GET /hlsv2/11470-vaapi-renderD128-video-hevc.mkv/destroy 
stremio  | hls-converter 11470-vaapi-renderD128-video-hevc.mkv has been requested to be destroyed
stremio  | hls-converter 11470-vaapi-renderD128-video-hevc.mkv destoyed
````
Run Powershell as admin user and open port 172.21.200.152:8080

````
netsh interface portproxy add v4tov4 listenport=8080 listenaddress=0.0.0.0 connectport=8080 connectaddress=172.21.200.152
````

Test stremio on web:

![alt text](stremio.png)

