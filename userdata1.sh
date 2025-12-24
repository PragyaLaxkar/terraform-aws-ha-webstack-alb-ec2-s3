#!/bin/bash

export DEBIAN_FRONTEND=noninteractive
export AWS_DEFAULT_REGION="${aws_region}"

apt-get update -y
apt-get install -y apache2 curl unzip

curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "/tmp/awscliv2.zip"
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install

BUCKET_NAME="${bucket_name}"

mkdir -p /var/www/html
aws s3 sync "s3://${BUCKET_NAME}/site/" /var/www/html/ --delete
chmod -R a+rX /var/www/html

cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tasty Bites - Online Food Ordering</title>
    <style>
        body { font-family: sans-serif; margin: 0; background-color: #f4f4f4; }
        header { background-color: #ff5722; color: white; padding: 1rem; text-align: center; }
        .container { max-width: 1200px; margin: 2rem auto; padding: 0 1rem; }
        .menu-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 2rem; }
        .menu-item { background: white; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 8px rgba(0,0,0,0.1); }
        /* CSS IMAGE STYLING 
           Ensures images are all the same size and cover the area nicely 
        */
        .menu-item img { width: 100%; height: 200px; object-fit: cover; }
        .content { padding: 1rem; }
        .price { font-weight: bold; font-size: 1.2rem; }
        button { background-color: #ff5722; color: white; border: none; padding: 0.5rem 1rem; border-radius: 5px; cursor: pointer; float: right; }
        button:hover { background-color: #e64a19; }
    </style>
</head>
<body>

    <header>
        <h1>Tasty Bites</h1>
    </header>

    <div class="container">
        <h2 style="text-align:center">Our Menu</h2>
        <div class="menu-grid">

            <div class="menu-item">
                <img src="images/pizza.png" alt="Pepperoni Pizza">
                <div class="content">
                    <h3>Classic Pepperoni</h3>
                    <p>Crispy crust with mozzarella and pepperoni.</p>
                    <span class="price">$14.99</span>
                    <button>Add to Cart</button>
                </div>
            </div>

            <div class="menu-item">
                <img src="images/burger.png" alt="Cheeseburger">
                <div class="content">
                    <h3>Ultimate Cheeseburger</h3>
                    <p>Juicy beef patty with cheddar and fresh veggies.</p>
                    <span class="price">$11.99</span>
                    <button>Add to Cart</button>
                </div>
            </div>

            <div class="menu-item">
                <img src="images/salad.png" alt="Fresh Salad">
                <div class="content">
                    <h3>Garden Salad</h3>
                    <p>Fresh greens, cucumbers, and tomatoes.</p>
                    <span class="price">$8.99</span>
                    <button>Add to Cart</button>
                </div>
            </div>

            <div class="menu-item">
                <img src="images/brownie.png" alt="Brownie">
                <div class="content">
                    <h3>Chocolate Brownie</h3>
                    <p>Warm fudge brownie with vanilla ice cream.</p>
                    <span class="price">$6.99</span>
                    <button>Add to Cart</button>
                </div>
            </div>

        </div>
    </div>

 </body>
 </html>
EOF

# Start Apache and enable it on boot
systemctl start apache2
systemctl enable apache2