# Репозиторий түбінен іске қосу: pwsh -File docs/build_erd.ps1
Add-Type -AssemblyName System.Drawing
$items = @(
 @{name='cities'; refs=@()}, @{name='branches'; refs=@('cities')}, @{name='warehouses'; refs=@('branches')}, @{name='departments'; refs=@()}, @{name='employees'; refs=@('branches','departments')},
 @{name='employee_shifts'; refs=@('employees','branches')}, @{name='categories'; refs=@()}, @{name='brands'; refs=@()}, @{name='suppliers'; refs=@('cities')}, @{name='products'; refs=@('categories','brands','suppliers')},
 @{name='discounts'; refs=@()}, @{name='purchase_orders'; refs=@('suppliers','branches')}, @{name='purchase_order_items'; refs=@('purchase_orders','products')}, @{name='warehouse_stock'; refs=@('warehouses','products')}, @{name='stock_movements'; refs=@('warehouses','products')},
 @{name='customers'; refs=@()}, @{name='customer_addresses'; refs=@('customers','cities')}, @{name='orders'; refs=@('branches','customers','employees','discounts')}, @{name='order_items'; refs=@('orders','products')}, @{name='payments'; refs=@('orders')},
 @{name='deliveries'; refs=@('orders','customer_addresses')}, @{name='returns'; refs=@('orders')}, @{name='return_items'; refs=@('returns','order_items')}, @{name='reviews'; refs=@('orders','customers','products')}, @{name='expenses'; refs=@('branches')}
)
$w=3000; $h=2200; $margin=100; $cellW=550; $cellH=350; $gapX=30; $gapY=35
$bmp=[System.Drawing.Bitmap]::new($w,$h)
$g=[System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode=[System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.Clear([System.Drawing.Color]::FromArgb(248,250,253))
$font=[System.Drawing.Font]::new('DejaVu Sans',22,[System.Drawing.FontStyle]::Bold)
$small=[System.Drawing.Font]::new('DejaVu Sans',17)
$title=[System.Drawing.Font]::new('DejaVu Sans',34,[System.Drawing.FontStyle]::Bold)
$ink=[System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(24,44,74))
$sub=[System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(67,86,111))
$edge=[System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(184,198,216),2)
$border=[System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(72,113,164),2)
$fill=[System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
$g.DrawString('TechMarket | 25 кестенің ER диаграммасы',$title,$ink,100,34)
$g.DrawString('Әр картадағы FK тізімі көрсетілген кестеге көптен-бірге байланысады.', $small,$sub,100,93)
$positions=@{}
for($i=0;$i -lt $items.Count;$i++){$col=$i%5;$row=[math]::Floor($i/5);$positions[$items[$i].name]=[System.Drawing.Rectangle]::new($margin+$col*($cellW+$gapX),165+$row*($cellH+$gapY),$cellW,$cellH)}
foreach($item in $items){$a=$positions[$item.name];foreach($ref in $item.refs){$b=$positions[$ref];$g.DrawLine($edge,$a.X+$a.Width/2,$a.Y+$a.Height/2,$b.X+$b.Width/2,$b.Y+$b.Height/2)}}
foreach($item in $items){$r=$positions[$item.name];$g.FillRectangle($fill,$r);$g.DrawRectangle($border,$r);$g.DrawString($item.name,$font,$ink,$r.X+18,$r.Y+18);$g.DrawString('PK: бірегей кілт',$small,$sub,$r.X+18,$r.Y+80);$y=$r.Y+135;foreach($ref in $item.refs){$g.DrawString('FK → '+$ref,$small,$sub,$r.X+18,$y);$y+=42}}
$out=Join-Path $PSScriptRoot 'erd.png'
$bmp.Save($out,[System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose();$bmp.Dispose();$font.Dispose();$small.Dispose();$title.Dispose();$ink.Dispose();$sub.Dispose();$edge.Dispose();$border.Dispose();$fill.Dispose()
Write-Output $out
