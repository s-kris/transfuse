#!/bin/bash
# Makes a home folder whose requests are in git, with a server beside it. Ana has pushed two changes:
# one of them is to a request that is changed here too. A third request here has a token typed into it.
# Usage: git-home.sh FOLDER
set -eu
mkdir -p "$1/Transfuse/Shop/Orders"; cd "$1"; at=$PWD
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
file() { printf '%b' "$2" > "$1.http"; }
as() { git config user.name "$1"; git config user.email "$1@a.test"; git config core.autocrlf input; }
git init -q --bare hub.git; git -C hub.git symbolic-ref HEAD refs/heads/main
cd Transfuse
git init -q; git symbolic-ref HEAD refs/heads/main; as Me
echo off > .updates; echo .updates > .gitignore
file Shop/Health 'GET {{host}}/health\n'
file 'Shop/Orders/1 Read' 'GET {{host}}/orders/1042\nAccept: application/json\n'
file 'Shop/Orders/2 Create' 'POST {{host}}/orders\n\n{"id": 1}\n'
echo 'host=localhost:8765' > Shop/variables.env
git add -A; git commit -qm First; git remote add origin ../hub.git; git push -q -u origin main
git clone -q "$at/hub.git" "$at/ana"; cd "$at/ana"; as Ana
file 'Shop/Orders/2 Create' 'POST {{host}}/orders?by=ana\n\n{"id": 1}\n'
file 'Shop/Orders/5 Update' 'PUT {{host}}/orders/1\n'
git add -A; git commit -qm Second; git push -q
cd "$at/Transfuse"
file 'Shop/Orders/1 Read' 'GET {{host}}/orders/1042\nAccept: text/plain\n'
file 'Shop/Orders/2 Create' 'POST {{host}}/orders?by=me\n\n{"id": 1}\n'
file 'Shop/Orders/4 Refund' 'POST {{host}}/orders/1/refund\nAuthorization: Bearer sk1234567890abcdef1234\n'
