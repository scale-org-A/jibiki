#!/bin/sh

# $1 = contributionid
curl -vvv -X DELETE \
    -u mangeot:michan \
    "https://jibiki.fr/jibiki/api/Cesselin/jpn/$1"
