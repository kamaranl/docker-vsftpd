#!/bin/sh -e
docker run -d --rm --name=vsftpd \
    -p 21:21 -p 30000-30010:30000-30010 \
    vsftpd:dev &&
    docker logs -ft vsftpd
