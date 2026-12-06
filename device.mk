LOCAL_PATH := device/motorola/hawaiip

PRODUCT_SHIPPING_API_LEVEL := 31

# Particoes dinamicas e Virtual A/B
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Vendor vem pronto (BOARD_PREBUILT_VENDORIMAGE): o build nao compila o vendor
PRODUCT_BUILD_VENDOR_IMAGE := false
PRODUCT_VIRTUAL_AB_OTA := true
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota.mk)

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

PRODUCT_PACKAGES += update_engine update_engine_sideload update_verifier
PRODUCT_PACKAGES_DEBUG += update_engine_client

# PENDENTE: PRODUCT_PACKAGES dos HALs, PRODUCT_COPY_FILES dos .rc, overlays, vendor makefile
# vendor.img pronto: $(call inherit-product, $(LOCAL_PATH)/rootdir.mk)
# vendor.img pronto: $(call inherit-product, $(LOCAL_PATH)/vintf.mk)
# vendor.img pronto: $(call inherit-product-if-exists, vendor/motorola/hawaiip/hawaiip-vendor.mk)

# vendor.img pronto: PRODUCT_PACKAGES += hawaiip_vendor_symlinks

DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay
# vendor.img pronto: $(call inherit-product, $(LOCAL_PATH)/props.mk)

# Postinstall do vendor (NAO VERIFICADO contra o payload OTA stock; optional=true para nao abortar o OTA)
AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/mtk_plpath_utils_ota \
    FILESYSTEM_TYPE_vendor=ext4 \
    POSTINSTALL_OPTIONAL_vendor=true
