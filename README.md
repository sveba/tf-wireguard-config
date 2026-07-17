# Helper for wireguard configs
You can use this repo to create "server" config and add peers to your wireguard. After `tofu apply` you can find the generated files in the `./output` folder. 

If you want to create a qr code for mobile clients, you can use:
`qrencode -r ./001-foo.conf -o foo.jpg`
