#!/bin/bash -e

# validate users file
! [ -f "$USERS_FILE" ] && {
    echo Error: missing users file "\"$USERS_FILE\"" 1>&2
    exit 1
}

! (($(wc -c <"$USERS_FILE"))) &&
    echo "ftpadmin:ftpadmin" >"$USERS_FILE"

echo >>"$USERS_FILE"

# process users from file
echo Processing users...
while IFS= read -ra line; do
    [ -z "$line" ] && continue

    username="${line%%:*}"
    password="${line#*:}"
    ftp_home=/var/ftp/"$username"

    # set default password
    [ "$username" == "$password" -a "$username" != ftpadmin ] &&
        password=changemenow

    # add new/missing users
    ! id "$username" &>/dev/null && {
        adduser -D "$username"
        mkdir -p "$ftp_home"
        echo Added user: "$username"
    }

    # reset permissions
    chown -R "$username":"$username" "$ftp_home"

    # reset password
    echo "$username:$password" | chpasswd &>/dev/null

    echo Processed: "$username"
done <"$USERS_FILE"

echo Starting service...
tail -F /var/log/vsftpd.log &
exec /usr/sbin/vsftpd /etc/vsftpd/vsftpd.conf
