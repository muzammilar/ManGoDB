# 🏃‍♂️🛢️ ManGoDB

A database that operates at Web Scale. Inspired by the original [dcramer/mongodb](https://github.com/dcramer/mangodb), ManGoDB is a go-based implementation of one of the fastest databases that ever existed.

## Operations Supported

|   Operation   | Interface | Support |
| :------------ | :------:  | ------: |
|    `INSERT`   |    WEB    |   ✅    |
|    `UPDATE`   |    WEB    |   ✅    |
|    `DELETE`   |    WEB    |   ✅    |
| `QUERY`/`GET` |    WEB    |   ❌     |
|    `INSERT`   |    SQL    |   TODO   |
|    `UPDATE`   |    SQL    |   TODO  |
|    `DELETE`   |    SQL    |   TODO  |
| `QUERY`/`GET` |    SQL    |   ❌   |



## Benchmarks


TODO

## Build

```sh
# Either
docker compose build --progress=plain
docker compose up
# Or
docker compose up --build
```
