param([switch]$CrearAcceso)

# ============================================================
#  Alice Coop - Lanzador grafico
#  Carpeta: la misma donde esta alice.exe (carpeta "bin")
#  Si algo falla, Alice-Coop.bat sigue funcionando como respaldo.
# ============================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$Carpeta = $PSScriptRoot
if (-not $Carpeta) { $Carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path }
$Exe      = Join-Path $Carpeta 'alice.exe'
$DllMod   = Join-Path $Carpeta 'xinput1_3.dll'
$IniMod   = Join-Path $Carpeta 'alice-coop.ini'
$IpFile   = Join-Path $Carpeta 'coop-ip.txt'
$CfgFile  = Join-Path $Carpeta 'launcher.cfg'
$IcoFile  = Join-Path $Carpeta 'Alice-Coop.ico'
$PsFile   = Join-Path $Carpeta 'Alice-Coop-Launcher.ps1'

function Crear-Acceso {
    $escritorio = [Environment]::GetFolderPath('Desktop')
    $ruta = Join-Path $escritorio 'Alice Coop.lnk'
    $w = New-Object -ComObject WScript.Shell
    $s = $w.CreateShortcut($ruta)
    $s.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $s.Arguments = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $PsFile + '"'
    $s.WorkingDirectory = $Carpeta
    if (Test-Path $IcoFile) { $s.IconLocation = $IcoFile }
    $s.Description = 'Lanzador del modo cooperativo de Alice'
    $s.Save()
    return $ruta
}

if ($CrearAcceso) {
    try {
        $r = Crear-Acceso
        [System.Windows.Forms.MessageBox]::Show("Acceso directo creado en el escritorio:`r`n$r", 'Alice Coop') | Out-Null
    } catch {
        [System.Windows.Forms.MessageBox]::Show("No se pudo crear el acceso directo:`r`n$($_.Exception.Message)", 'Alice Coop') | Out-Null
    }
    exit
}

# ---------- configuracion guardada (launcher.cfg) ----------
$cfg = @{ rate = '0'; snaps = '0'; maxpackets = '0'; packetdup = '0'; svfps = '0' }
function Cargar-Config {
    if (Test-Path $CfgFile) {
        foreach ($l in (Get-Content $CfgFile -ErrorAction SilentlyContinue)) {
            if ($l -match '^\s*([^=#]+?)\s*=\s*(.*?)\s*$') { $cfg[$matches[1]] = $matches[2] }
        }
    }
}
function Guardar-Config {
    $lineas = @()
    foreach ($k in $cfg.Keys) { $lineas += ($k + '=' + $cfg[$k]) }
    try { Set-Content -Path $CfgFile -Value $lineas -Encoding ASCII } catch { }
}
Cargar-Config

# ---------- IPs de esta PC ----------
function Obtener-Ips {
    $res = @()
    try {
        foreach ($n in [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
            if ([string]$n.OperationalStatus -ne 'Up') { continue }
            $tipoRaw = [string]$n.NetworkInterfaceType
            if ($tipoRaw -eq 'Loopback' -or $tipoRaw -eq 'Tunnel') { continue }
            $tipo = $tipoRaw
            if ($tipoRaw -eq 'Ethernet') { $tipo = 'Cable' }
            elseif ($tipoRaw -eq 'Wireless80211') { $tipo = 'Wi-Fi' }
            foreach ($u in $n.GetIPProperties().UnicastAddresses) {
                if ($u.Address.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork) { continue }
                $ip = $u.Address.ToString()
                if ($ip.StartsWith('169.254.')) { continue }
                $res += ($ip + '    (' + $tipo + ' - ' + $n.Name + ')')
            }
        }
    } catch { }
    return $res
}

function Texto-Estado {
    $l = @()
    if (Test-Path $Exe) { $l += 'alice.exe: OK' } else { $l += 'alice.exe: NO ENCONTRADO (este lanzador debe estar en la carpeta bin)' }
    if (Test-Path $DllMod) {
        $d = Get-Item $DllMod
        $l += ('Mod (xinput1_3.dll): OK - ' + $d.LastWriteTime.ToString('dd/MM/yyyy HH:mm'))
    } else {
        $l += 'Mod (xinput1_3.dll): FALTA - sin el no hay coop'
    }
    if (-not (Test-Path $IniMod)) { $l += 'alice-coop.ini: se crea al abrir el juego por primera vez' }
    return ($l -join "`r`n")
}

# ---------- ventana ----------
$colFondo  = [System.Drawing.Color]::FromArgb(26, 24, 38)
$colPanel  = [System.Drawing.Color]::FromArgb(38, 35, 56)
$colTexto  = [System.Drawing.Color]::FromArgb(235, 235, 245)
$colSuave  = [System.Drawing.Color]::FromArgb(160, 160, 185)
$colAzul   = [System.Drawing.Color]::FromArgb(60, 120, 215)
$colRosa   = [System.Drawing.Color]::FromArgb(200, 70, 140)
$colGris   = [System.Drawing.Color]::FromArgb(70, 66, 96)

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Alice Coop - Lanzador'
$form.ClientSize = New-Object System.Drawing.Size(560, 640)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox = $false
$form.BackColor = $colFondo
$form.ForeColor = $colTexto
$form.Font = New-Object System.Drawing.Font('Segoe UI', 10)
if (Test-Path $IcoFile) { try { $form.Icon = New-Object System.Drawing.Icon($IcoFile) } catch { } }

function Nueva-Etiqueta($padre, $texto, $x, $y, $w, $h, $tam, $negrita, $color) {
    $e = New-Object System.Windows.Forms.Label
    $e.Text = $texto
    $e.Location = New-Object System.Drawing.Point($x, $y)
    $e.Size = New-Object System.Drawing.Size($w, $h)
    $estilo = [System.Drawing.FontStyle]::Regular
    if ($negrita) { $estilo = [System.Drawing.FontStyle]::Bold }
    $e.Font = New-Object System.Drawing.Font('Segoe UI', [single]$tam, $estilo)
    $e.ForeColor = $color
    $e.BackColor = [System.Drawing.Color]::Transparent
    $padre.Controls.Add($e)
    return $e
}
function Nuevo-Boton($padre, $texto, $x, $y, $w, $h, $color) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $texto
    $b.Location = New-Object System.Drawing.Point($x, $y)
    $b.Size = New-Object System.Drawing.Size($w, $h)
    $b.FlatStyle = 'Flat'
    $b.FlatAppearance.BorderSize = 0
    $b.BackColor = $color
    $b.ForeColor = [System.Drawing.Color]::White
    $b.Cursor = [System.Windows.Forms.Cursors]::Hand
    $padre.Controls.Add($b)
    return $b
}
function Nuevo-Check($padre, $texto, $x, $y, $w) {
    $c = New-Object System.Windows.Forms.CheckBox
    $c.Text = $texto
    $c.Location = New-Object System.Drawing.Point($x, $y)
    $c.Size = New-Object System.Drawing.Size($w, 24)
    $c.ForeColor = $colTexto
    $c.BackColor = [System.Drawing.Color]::Transparent
    $padre.Controls.Add($c)
    return $c
}
function Nuevo-Panel($x, $y, $w, $h) {
    $p = New-Object System.Windows.Forms.Panel
    $p.Location = New-Object System.Drawing.Point($x, $y)
    $p.Size = New-Object System.Drawing.Size($w, $h)
    $p.BackColor = $colPanel
    $form.Controls.Add($p)
    return $p
}

# -- titulo --
$null = Nueva-Etiqueta $form 'Alice Coop' 20 12 400 44 24 $true $colTexto
$null = Nueva-Etiqueta $form 'Modo cooperativo en red local' 22 58 400 24 10 $false $colSuave

# -- tu red --
$pRed = Nuevo-Panel 20 94 520 130
$null = Nueva-Etiqueta $pRed 'Tus direcciones IP (usa la 192.168... o 10... y dasela al otro jugador)' 10 6 500 22 9 $false $colSuave
$lista = New-Object System.Windows.Forms.ListBox
$lista.Location = New-Object System.Drawing.Point(10, 30)
$lista.Size = New-Object System.Drawing.Size(380, 92)
$lista.BackColor = $colFondo
$lista.ForeColor = $colTexto
$lista.BorderStyle = 'FixedSingle'
$lista.Font = New-Object System.Drawing.Font('Consolas', [single]10)
$pRed.Controls.Add($lista)
function Refrescar-Ips {
    $lista.Items.Clear()
    $ips = Obtener-Ips
    foreach ($i in $ips) { [void]$lista.Items.Add($i) }
    if ($lista.Items.Count -gt 0) { $lista.SelectedIndex = 0 }
}
$btnCopiar = Nuevo-Boton $pRed 'Copiar IP' 400 30 110 38 $colGris
$btnRefrescar = Nuevo-Boton $pRed 'Actualizar' 400 74 110 38 $colGris
$btnCopiar.Add_Click({
    if ($lista.SelectedItem) {
        $ip = ([string]$lista.SelectedItem).Split(' ')[0]
        [System.Windows.Forms.Clipboard]::SetText($ip)
        $btnCopiar.Text = 'Copiada'
    }
})
$btnRefrescar.Add_Click({ Refrescar-Ips; $btnCopiar.Text = 'Copiar IP' })
Refrescar-Ips

# -- jugar --
$pJugar = Nuevo-Panel 20 236 520 150
$null = Nueva-Etiqueta $pJugar 'Jugar' 10 6 200 24 11 $true $colTexto
$btnHost = Nuevo-Boton $pJugar 'Ser HOST (crear la partida)' 10 36 500 46 $colAzul
$null = Nueva-Etiqueta $pJugar 'IP del host:' 10 100 100 24 10 $false $colTexto
$txtIp = New-Object System.Windows.Forms.TextBox
$txtIp.Location = New-Object System.Drawing.Point(110, 96)
$txtIp.Size = New-Object System.Drawing.Size(160, 28)
$txtIp.BackColor = $colFondo
$txtIp.ForeColor = $colTexto
$txtIp.BorderStyle = 'FixedSingle'
if (Test-Path $IpFile) {
    $guardada = (Get-Content $IpFile -ErrorAction SilentlyContinue | Select-Object -First 1)
    if ($guardada) { $txtIp.Text = ([string]$guardada).Trim() }
}
$pJugar.Controls.Add($txtIp)
$btnCliente = Nuevo-Boton $pJugar 'Ser CLIENTE (unirme)' 280 90 230 40 $colRosa

# -- red --
$pOpc = Nuevo-Panel 20 398 520 130
$null = Nueva-Etiqueta $pOpc 'Red (si hay lag, prueba activar estas opciones)' 10 6 480 24 11 $true $colTexto
$chkRate = Nuevo-Check $pOpc 'rate 100000 (mas ancho de banda)' 10 36 250
$chkSnaps = Nuevo-Check $pOpc 'snaps 40 (mas actualizaciones)' 265 36 250
$chkMax = Nuevo-Check $pOpc 'cl_maxpackets 60 (enviar mas)' 10 64 250
$chkDup = Nuevo-Check $pOpc 'cl_packetdup 2 (ayuda con Wi-Fi)' 265 64 250
$chkFps = Nuevo-Check $pOpc 'sv_fps 40 (solo HOST, experimental)' 10 92 400
$chkRate.Checked  = ($cfg['rate'] -eq '1')
$chkSnaps.Checked = ($cfg['snaps'] -eq '1')
$chkMax.Checked   = ($cfg['maxpackets'] -eq '1')
$chkDup.Checked   = ($cfg['packetdup'] -eq '1')
$chkFps.Checked   = ($cfg['svfps'] -eq '1')

# -- herramientas --
$btnCarpeta = Nuevo-Boton $form 'Abrir carpeta' 20 540 120 34 $colGris
$btnIni = Nuevo-Boton $form 'Editar .ini' 148 540 120 34 $colGris
$btnLog = Nuevo-Boton $form 'Ultimo log' 276 540 120 34 $colGris
$btnAcceso = Nuevo-Boton $form 'Acceso directo' 404 540 136 34 $colGris

# -- estado --
$lblEstado = Nueva-Etiqueta $form (Texto-Estado) 20 584 520 52 9 $false $colSuave

# ---------- acciones ----------
function Argumentos-Comunes {
    $a = @('-RunningFromAlice2', '+set', 'sv_maxclients', '2')
    if ($chkRate.Checked)  { $a += @('+set', 'rate', '100000') }
    if ($chkSnaps.Checked) { $a += @('+set', 'snaps', '40') }
    if ($chkMax.Checked)   { $a += @('+set', 'cl_maxpackets', '60') }
    if ($chkDup.Checked)   { $a += @('+set', 'cl_packetdup', '2') }
    return $a
}
function Guardar-Opciones {
    if ($chkRate.Checked)  { $cfg['rate'] = '1' } else { $cfg['rate'] = '0' }
    if ($chkSnaps.Checked) { $cfg['snaps'] = '1' } else { $cfg['snaps'] = '0' }
    if ($chkMax.Checked)   { $cfg['maxpackets'] = '1' } else { $cfg['maxpackets'] = '0' }
    if ($chkDup.Checked)   { $cfg['packetdup'] = '1' } else { $cfg['packetdup'] = '0' }
    if ($chkFps.Checked)   { $cfg['svfps'] = '1' } else { $cfg['svfps'] = '0' }
    Guardar-Config
}
function Aviso($texto) {
    [System.Windows.Forms.MessageBox]::Show($texto, 'Alice Coop') | Out-Null
}
function Lanzar($modo) {
    if (-not (Test-Path $Exe)) { Aviso 'No encuentro alice.exe. Este lanzador debe estar en la carpeta bin del juego.'; return }
    $a = Argumentos-Comunes
    if ($modo -eq 'host') {
        if ($chkFps.Checked) { $a += @('+set', 'sv_fps', '40') }
    } else {
        $ip = $txtIp.Text.Trim()
        if ($ip -notmatch '^\d{1,3}(\.\d{1,3}){3}$') { Aviso 'Escribe la IP del host, por ejemplo 192.168.1.50'; return }
        try { Set-Content -Path $IpFile -Value $ip -Encoding ASCII } catch { }
        $a += @('+connect', $ip)
    }
    Guardar-Opciones
    try {
        Start-Process -FilePath $Exe -ArgumentList $a -WorkingDirectory $Carpeta
        $form.Close()
    } catch {
        Aviso ('No se pudo abrir el juego: ' + $_.Exception.Message)
    }
}
$btnHost.Add_Click({ Lanzar 'host' })
$btnCliente.Add_Click({ Lanzar 'cliente' })
$btnCarpeta.Add_Click({ Start-Process explorer.exe -ArgumentList ('"' + $Carpeta + '"') })
$btnIni.Add_Click({
    if (Test-Path $IniMod) { Start-Process notepad.exe -ArgumentList ('"' + $IniMod + '"') }
    else { Aviso 'Todavia no existe alice-coop.ini. Se crea al abrir el juego con el mod.' }
})
$btnLog.Add_Click({
    $u = Get-ChildItem -Path $Carpeta -Filter 'alice-coop_*.log' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($u) { Start-Process notepad.exe -ArgumentList ('"' + $u.FullName + '"') }
    else { Aviso 'Todavia no hay logs del mod.' }
})
$btnAcceso.Add_Click({
    try { $r = Crear-Acceso; Aviso ('Acceso directo creado en el escritorio:' + "`r`n" + $r) }
    catch { Aviso ('No se pudo crear el acceso directo: ' + $_.Exception.Message) }
})
$form.Add_FormClosing({ Guardar-Opciones })

[void]$form.ShowDialog()
