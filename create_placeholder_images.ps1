# Script PowerShell pour créer des images placeholder pour la documentation Kali Linux

Add-Type -AssemblyName System.Drawing

# Configuration
$imagesDir = "d:\PF2026 COUR\DNS\MarkDNS\images"
$images = @{
    "kali_logo.png" = "Kali Linux Logo";
    "nmap_scan.png" = "Nmap Network Scan Example";
    "metasploit_framework.png" = "Metasploit Framework Interface";
    "wireshark_capture.png" = "Wireshark Packet Capture";
    "burp_suite.png" = "Burp Suite Web Testing";
    "terminal_commands.png" = "Terminal Commands";
}

foreach ($imageName in $images.Keys) {
    $imagePath = Join-Path $imagesDir $imageName
    $description = $images[$imageName]
    
    # Créer une image 800x600 avec un fond bleu et du texte
    $bitmap = New-Object System.Drawing.Bitmap(800, 600)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    
    # Remplir avec un dégradé bleu
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(52, 73, 94))
    $graphics.FillRectangle($brush, 0, 0, 800, 600)
    
    # Ajouter du texte
    $font = New-Object System.Drawing.Font("Arial", 24, [System.Drawing.FontStyle]::Bold)
    $textBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $graphics.DrawString($description, $font, $textBrush, 50, 250)
    
    # Ajouter du texte plus petit
    $smallFont = New-Object System.Drawing.Font("Arial", 14)
    $graphics.DrawString("Kali Linux 2025", $smallFont, $textBrush, 50, 320)
    $graphics.DrawString("Documentation Screenshot", $smallFont, $textBrush, 50, 350)
    
    # Sauvegarder l'image
    $bitmap.Save($imagePath, [System.Drawing.Imaging.ImageFormat]::Png)
    
    # Libérer les ressources
    $graphics.Dispose()
    $bitmap.Dispose()
    $font.Dispose()
    $smallFont.Dispose()
    $brush.Dispose()
    $textBrush.Dispose()
    
    Write-Host "[OK] Created: $imagePath"
}

Write-Host "All placeholder images created successfully!"
