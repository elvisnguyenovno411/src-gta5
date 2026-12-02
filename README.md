# src-gta5

Các nghề (job) cho server FiveM Qbox, viết bằng Lua với ox_lib, ox_inventory và ox_target.

Repo này chính là thư mục `resources/[jobs]` của server. `server.cfg` đã có `ensure [jobs]`, nên mọi resource trong đây tự chạy khi server khởi động.

## Cấu trúc

Mỗi nghề là một resource riêng, gom theo nhóm bằng thư mục có ngoặc vuông:

```
[jobs]/
  [nong_nghiep]/      trồng trọt, thu hoạch
    trong_ca_phe/     fxmanifest.lua, config.lua, client.lua, server.lua
  [chan_nuoi]/        vật nuôi
    vat_sua_bo/
  nha_hang/           nghề có nghiệp vụ riêng
```

Quy trình làm việc giữa Claude và Codex: xem `gta5.md`.
