#!/bin/sh -xe
export GOTOOLCHAIN=local

if [ -n "${TARGET}" ]; then
    crossarg="--cross-file /karaberus/ci/${TARGET}.ini"
    SYSROOT="/usr/${TARGET}"
fi

IMAGE=/karaberus/image
BUILDDIR=/build

mkdir -p ${IMAGE}/etc
cp -r /etc/ssl ${IMAGE}/etc/

meson setup "${BUILDDIR}" /karaberus --buildtype release -Dbuiltin_oidc_env=false -Dbuiltin_s3_env=false -Dnetwork_tests=disabled --libdir lib --strip -Db_lto=true -Db_pie=true --prefix ${IMAGE} $crossarg
[ "$1" = "--tests" ] && meson test -C "${BUILDDIR}" --verbose
meson install -C "${BUILDDIR}" --tags runtime

mkdir "${IMAGE}/tmp"
chmod 1777 "${IMAGE}/tmp"

SYSROOT=${SYSROOT} /karaberus/ci/copyimglibs.py "${IMAGE}" "${IMAGE}/bin/karaberus"

ln -s "lib" "${IMAGE}/lib64"

cp /etc/ld.so.conf "${IMAGE}/etc/ld.so.conf"
cp -r /etc/ld.so.conf.d "${IMAGE}/etc/ld.so.conf.d"

ldconfig -r "${IMAGE}"

golangci-lint cache status
