#เข้าภืง Desktop
cd desktop
# ปลดล็อกรันสคริปต์ชั่วคราว (Auto Unlock)
Set-ExecutionPolicy Bypass -Scope Process -Force
# ============================================================
#  Script Name : Fix-DriveShare.ps1
#  Description : Auto-enable script execution, fix Network Drive Share issue
#                - AllowInsecureGuestAuth = 1
#                - RequireSecuritySignature = $false
#  Author      : Teuan
# ============================================================


Write-Host "⚙️  สคริปต์แก้ไขปัญหา Drive Share (by Teuan)" -ForegroundColor Cyan
Write-Host "---------------------------------------------------"

# ตรวจสอบสิทธิ์ Admin
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ กรุณาเปิด PowerShell แบบ 'Run as Administrator'" -ForegroundColor Red
    exit
}

$confirm = Read-Host "คุณต้องการดำเนินการ Fix Drive Share หรือไม่? (Y/N)"

if ($confirm -match '^[Yy]$') {

    Write-Host "`n🔧 กำลังดำเนินการ..." -ForegroundColor Yellow

    try {
        # ตรวจสอบและสร้าง Path ถ้ายังไม่มี
        if (-not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters")) {
            New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation" -Name "Parameters" -Force | Out-Null
            Write-Host "🆕 สร้างโฟลเดอร์ Parameters สำเร็จ"
        }

        # ตั้งค่า AllowInsecureGuestAuth = 1
        New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" `
                         -Name "AllowInsecureGuestAuth" `
                         -PropertyType DWord `
                         -Value 1 `
                         -Force | Out-Null
        Write-Host "✅ ตั้งค่า AllowInsecureGuestAuth = 1 สำเร็จ!" -ForegroundColor Green

        # ตรวจสอบว่าโมดูล SMB พร้อมหรือไม่
        if (Get-Command Get-SmbClientConfiguration -ErrorAction SilentlyContinue) {
            $current = (Get-SmbClientConfiguration).RequireSecuritySignature
            if ($current -eq $true) {
                Write-Host "⚠️  RequireSecuritySignature = True, กำลังตั้งค่าเป็น False..."
                Set-SmbClientConfiguration -RequireSecuritySignature $false -Force | Out-Null
                Write-Host "✅ ตั้งค่า RequireSecuritySignature = False สำเร็จ!" -ForegroundColor Green
            } else {
                Write-Host "✅ ค่า RequireSecuritySignature เป็น False อยู่แล้ว" -ForegroundColor Green
            }
        } else {
            Write-Host "⚠️  ไม่พบโมดูล SMB (คำสั่ง Get-SmbClientConfiguration) ข้ามขั้นตอนนี้" -ForegroundColor Yellow
        }

        # ถามว่าจะรีสตาร์ทบริการไหม
        $restart = Read-Host "ต้องการรีสตาร์ทบริการ LanmanWorkstation ทันทีหรือไม่? (Y/N)"
        if ($restart -match '^[Yy]$') {
            Restart-Service LanmanWorkstation -Force
            Write-Host "🔄 รีสตาร์ทบริการ LanmanWorkstation แล้ว" -ForegroundColor Green
        } else {
            Write-Host "⚠️  กรุณารีสตาร์ทเครื่องหรือบริการภายหลัง เพื่อให้ค่ามีผล" -ForegroundColor Yellow
        }

        Write-Host "`n✅ การแก้ไขเสร็จสิ้นเรียบร้อยแล้ว!" -ForegroundColor Cyan

    } catch {
        Write-Host "❌ เกิดข้อผิดพลาด: $($_.Exception.Message)" -ForegroundColor Red
    }

} else {
    Write-Host "`n🚫 ยกเลิกการดำเนินการโดยผู้ใช้" -ForegroundColor Red
}
