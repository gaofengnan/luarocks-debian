luarocks_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-all}  # luarocks is Architecture: all, there is only one package

./build_debian.sh $1 $2 $3
./build_src.sh $1 $2
