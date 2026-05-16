wally install
argon sourcemap -o sourcemap.json -n
wally-package-types --sourcemap sourcemap.json ServerPackages/
wally-package-types --sourcemap sourcemap.json Packages/
