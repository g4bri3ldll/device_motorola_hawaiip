# device_motorola_hawaiip

Árvore de device (LineageOS 19.1) para o Motorola moto g22 (hawaiip, MT6765).

**Estado: não compilada e não testada em aparelho.** Extraída à mão da super stock.

## Como funciona
- O vendor NÃO é compilado: o build usa o vendor.img stock pronto (`BOARD_PREBUILT_VENDORIMAGE`), com a política SELinux e o AVB da stock.
- Boot, kernel, dtbo e recovery vêm prontos em `prebuilt/` (kernel stock 4.19.191).
- AVB com a chave de teste do AOSP; super de 5 GB, grupo `main`, Virtual A/B.

## Pasta do vendor
Clone `vendor_motorola_hawaiip` em `vendor/motorola/hawaiip` e gere o `vendor.img` com o script dele, a partir da sua super.img stock.

## Referência
`proprietary-files.txt`, `rootdir.mk`, `vintf.mk` e `props.mk` ficaram prontos para uma futura compilação do vendor a partir dos blobs, mas o `device.mk` não os herda mais (linhas comentadas "vendor.img pronto").

## Pendências conhecidas
- Nunca compilada nem testada em aparelho.
- AVB: o vendor.img stock tem rodapé com `Algorithm: NONE`. Não foi confirmado que o avbtool do build aceita esse descritor no vbmeta_vendor.
- Espaço: system + product do Lineage precisam caber em 4918300672 bytes (grupo `main` menos o vendor de 448311296).
- Postinstall do vendor (`bin/mtk_plpath_utils_ota`): não verificado contra o payload OTA stock; `optional=true`.
- SELinux: a política 31.0 do vendor stock com plataforma 12L depende do mapeamento do Treble e não foi testada.
