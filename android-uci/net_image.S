// libstockfish_net.so: the network once, already unpacked, for every 64-bit
// ARM engine process. The processes map this file, so they share one copy and
// Android can drop its pages at any time. Both files come from
// write_net_image.cpp; read by Network::mapped_default (nnue/network.cpp).
    .section .rodata.nexa_net, "a", %progbits

    .balign 16384
    .globl nexa_net_image
    .type nexa_net_image, %object
nexa_net_image:
    .incbin "net_image.bin"
    .globl nexa_net_image_end
nexa_net_image_end:
    .size nexa_net_image, nexa_net_image_end - nexa_net_image

    // The small evaluation layers in the order of the build without dot
    // product instructions, on pages of their own.
    .balign 16384
    .globl nexa_net_plain_layers
    .type nexa_net_plain_layers, %object
nexa_net_plain_layers:
    .incbin "net_plain_layers.bin"
    .globl nexa_net_plain_layers_end
nexa_net_plain_layers_end:
    .size nexa_net_plain_layers, nexa_net_plain_layers_end - nexa_net_plain_layers

    .section .note.GNU-stack, "", %progbits
