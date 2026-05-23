#Requires -Version 5.1
<#
  Swiss ToolsBox v3.0
  Usage : powershell -ExecutionPolicy Bypass -File Main.ps1
#>

# -- Assemblies WPF ------------------------------------------
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms, System.Drawing

# -- Elevation admin -----------------------------------------
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltinRole]"Administrator")) {
    Start-Process powershell "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

# -- Chemin du script -----------------------------------------
$script:Root = Split-Path -Parent $MyInvocation.MyCommand.Path

# -- Dot-source helpers ---------------------------------------
. "$script:Root\Modules\Helpers.ps1"

# -- Registre preferences -------------------------------------
$script:RegPath = "HKCU:\SOFTWARE\SwissToolsBox"

# --------------------------------------------------------------
#  SPLASH -- DISCLAIMER
# --------------------------------------------------------------
$skipDisclaimer = (Get-Pref "SkipDisclaimer" 0) -eq 1

if (-not $skipDisclaimer) {
    $splashXaml = @'
<Window
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    Title="Swiss ToolsBox -- Avertissement"
    Height="520" Width="600"
    WindowStartupLocation="CenterScreen"
    WindowStyle="None"
    AllowsTransparency="False"
    Background="#0F172A"
    ResizeMode="NoResize">
  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <StackPanel Grid.Row="0" VerticalAlignment="Center" Margin="50,40">
      <!-- Logo -->
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,0,0,30">
        <TextBlock Text="&#9881;" Foreground="#3B82F6" FontSize="36" VerticalAlignment="Center" Margin="0,0,12,0"/>
        <StackPanel VerticalAlignment="Center">
          <TextBlock Text="SWISS TOOLSBOX" Foreground="#F1F5F9" FontSize="22" FontWeight="Bold"/>
          <TextBlock Text="v3.0 -- Windows System Manager" Foreground="#64748B" FontSize="12"/>
        </StackPanel>
      </StackPanel>

      <!-- Disclaimer box -->
      <Border Background="#1E293B" BorderBrush="#334155" BorderThickness="1" CornerRadius="10" Padding="24,20">
        <StackPanel>
          <StackPanel Orientation="Horizontal" Margin="0,0,0,14">
            <TextBlock Text="&#9888;" Foreground="#F59E0B" FontSize="20" Margin="0,0,10,0" VerticalAlignment="Center"/>
            <TextBlock Text="Avertissement important" Foreground="#F1F5F9" FontSize="16" FontWeight="SemiBold" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock TextWrapping="Wrap" Foreground="#CBD5E1" FontSize="13" LineHeight="22">
Swiss ToolsBox est un outil de gestion systeme avance. Certaines fonctionnalites modifient des parametres Windows, suppriment des fichiers ou desinstallent des applications.
          </TextBlock>
          <TextBlock TextWrapping="Wrap" Foreground="#CBD5E1" FontSize="13" LineHeight="22" Margin="0,10,0,0">
Toute utilisation est sous votre entiere responsabilite. Swiss ToolsBox et ses developpeurs ne pourront etre tenus responsables des dommages directs ou indirects causes par une mauvaise manipulation, une fausse manoeuvre ou un usage inapproprie de l'outil.
          </TextBlock>
          <TextBlock TextWrapping="Wrap" Foreground="#94A3B8" FontSize="12" Margin="0,10,0,0">
Avant toute operation sensible, creez un point de restauration systeme.
          </TextBlock>
        </StackPanel>
      </Border>

      <!-- Checkboxes -->
      <CheckBox x:Name="CbAccept" Foreground="#F1F5F9" FontSize="13" Margin="0,20,0,8" Cursor="Hand">
        <TextBlock Text="J'ai lu et j'accepte -- j'utilise cet outil sous ma seule responsabilite" TextWrapping="Wrap" Foreground="#F1F5F9"/>
      </CheckBox>
      <CheckBox x:Name="CbSkip" Foreground="#64748B" FontSize="12" Cursor="Hand">
        <TextBlock Text="Ne plus afficher a chaque demarrage" Foreground="#64748B"/>
      </CheckBox>
    </StackPanel>

    <!-- Footer -->
    <Border Grid.Row="1" Background="#1E293B" Padding="50,16">
      <Grid>
        <TextBlock Text="Swiss ToolsBox v3.0" Foreground="#334155" FontSize="11" VerticalAlignment="Center"/>
        <Button x:Name="BtnStart" Content="Demarrer Swiss ToolsBox" HorizontalAlignment="Right"
                IsEnabled="False" Cursor="Hand" Padding="20,10">
          <Button.Style>
            <Style TargetType="Button">
              <Setter Property="Background"      Value="#2563EB"/>
              <Setter Property="Foreground"      Value="White"/>
              <Setter Property="BorderThickness" Value="0"/>
              <Setter Property="FontSize"        Value="13"/>
              <Setter Property="FontWeight"      Value="SemiBold"/>
              <Setter Property="Template">
                <Setter.Value>
                  <ControlTemplate TargetType="Button">
                    <Border Background="{TemplateBinding Background}" CornerRadius="8"
                            Padding="{TemplateBinding Padding}" Opacity="{TemplateBinding Opacity}">
                      <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                  </ControlTemplate>
                </Setter.Value>
              </Setter>
              <Style.Triggers>
                <Trigger Property="IsEnabled"   Value="False"><Setter Property="Opacity" Value="0.35"/></Trigger>
                <Trigger Property="IsMouseOver" Value="True"> <Setter Property="Background" Value="#1D4ED8"/></Trigger>
              </Style.Triggers>
            </Style>
          </Button.Style>
        </Button>
      </Grid>
    </Border>
  </Grid>
</Window>
'@

    $splashReader = [System.Xml.XmlNodeReader]::new([xml]$splashXaml)
    $splash       = [Windows.Markup.XamlReader]::Load($splashReader)

    $cbAccept = $splash.FindName("CbAccept")
    $cbSkip   = $splash.FindName("CbSkip")
    $btnStart = $splash.FindName("BtnStart")

    $cbAccept.Add_Checked({   $btnStart.IsEnabled = $true  })
    $cbAccept.Add_Unchecked({ $btnStart.IsEnabled = $false })

    $btnStart.Add_Click({
        if ($cbSkip.IsChecked) { Set-Pref "SkipDisclaimer" 1 }
        $splash.Close()
    })

    # Scan dependances en arriere-plan pendant le disclaimer
    [System.Threading.Tasks.Task]::Run([System.Action]{
        . "$script:Root\Modules\Dependencies.ps1"
        foreach ($dep in $script:DepList) {
            $res = Test-Dependency $dep.Id
            $script:DepResults[$dep.Id] = $res
        }
    }) | Out-Null

    $result = $splash.ShowDialog()
    if ($btnStart.IsEnabled -eq $false -or -not $cbAccept.IsChecked) { exit }
}

# --------------------------------------------------------------
#  CHARGEMENT FEN?TRE PRINCIPALE
# --------------------------------------------------------------

# Charger le XAML depuis fichier
$xamlPath = "$script:Root\MainWindow.xaml"
[xml]$XAML = Get-Content $xamlPath -Encoding UTF8

$reader      = [System.Xml.XmlNodeReader]::new($XAML)
$script:Win  = [Windows.Markup.XamlReader]::Load($reader)

if (-not $script:Win) {
    [System.Windows.MessageBox]::Show("Erreur : impossible de charger MainWindow.xaml", "Swiss ToolsBox")
    exit
}

# -- Dot-source tous les modules ------------------------------
. "$script:Root\Modules\System.ps1"
. "$script:Root\Modules\Network.ps1"
. "$script:Root\Modules\Clean.ps1"
. "$script:Root\Modules\Security.ps1"
. "$script:Root\Modules\BenchGamingDriversRepair.ps1"
. "$script:Root\Modules\Dependencies.ps1"
. "$script:Root\Modules\Software.ps1"
. "$script:Root\Modules\BloatInstall.ps1"

# -- Fonction FindControl -------------------------------------
function Get-AllControls($parent) {
    if (-not $parent) { return }
    $children = [System.Windows.LogicalTreeHelper]::GetChildren($parent)
    foreach ($child in $children) {
        $name = $null
        try { $name = $child.Name } catch {}
        if ($name -and $name -ne "" -and -not $script:ControlCache.ContainsKey($name)) {
            $script:ControlCache[$name] = $child
        }
        Get-AllControls $child
    }
}

function FC($n) {
    if (-not $script:ControlCache) { $script:ControlCache = @{} }
    if ($script:ControlCache.ContainsKey($n)) { return $script:ControlCache[$n] }
    $ctrl = $script:Win.FindName($n)
    if ($ctrl) { $script:ControlCache[$n] = $ctrl; return $ctrl }
    # Fallback: walk tree
    if ($script:ControlCache.Count -eq 0) { Get-AllControls $script:Win }
    if ($script:ControlCache.ContainsKey($n)) { return $script:ControlCache[$n] }
    return $n  # return string as last resort (will show error if method called on it)
}

$script:ControlCache = @{}

# --------------------------------------------------------------
#  NAVIGATION
# --------------------------------------------------------------
$script:NavMap = @{
    System       = @{ Page="P_System";       Btn="N_System"   }
    Bloat        = @{ Page="P_Bloat";        Btn="N_Bloat"    }
    Network      = @{ Page="P_Network";      Btn="N_Network"  }
    Clean        = @{ Page="P_Clean";        Btn="N_Clean"    }
    Security     = @{ Page="P_Security";     Btn="N_Security" }
    Bench        = @{ Page="P_Bench";        Btn="N_Bench"    }
    Gaming       = @{ Page="P_Gaming";       Btn="N_Gaming"   }
    Drivers      = @{ Page="P_Drivers";      Btn="N_Drivers"  }
    Repair       = @{ Page="P_Repair";       Btn="N_Repair"   }
    Dependencies = @{ Page="P_Dependencies"; Btn="N_Dependencies" }
    Software     = @{ Page="P_Software";     Btn="N_Software" }
    Install      = @{ Page="P_Install";      Btn="N_Install"  }
}

$script:StyleOn  = $script:Win.Resources["NavBtnOn"]
$script:StyleOff = $script:Win.Resources["NavBtn"]

$script:NavClick = {
    param($s, $e)
    $tag = $s.Tag
    foreach ($k in $script:NavMap.Keys) {
        $page = $script:Win.FindName($script:NavMap[$k].Page)
        $btn  = $script:Win.FindName($script:NavMap[$k].Btn)
        if ($page) { $page.Visibility = "Collapsed" }
        if ($btn)  { $btn.Style = $script:StyleOff  }
    }
    $activePage = $script:Win.FindName($script:NavMap[$tag].Page)
    $activeBtn  = $script:Win.FindName($script:NavMap[$tag].Btn)
    if ($activePage) { $activePage.Visibility = "Visible"  }
    if ($activeBtn)  { $activeBtn.Style = $script:StyleOn  }
}

foreach ($k in $script:NavMap.Keys) {
    $btn = $script:Win.FindName($script:NavMap[$k].Btn)
    if ($btn) { $btn.Add_Click($script:NavClick) }
}

# --------------------------------------------------------------
#  C?BLAGE EVENEMENTS (apres Show via Add_Loaded)
# --------------------------------------------------------------
$script:Win.Add_Loaded({
    # Build control cache from logical tree
    Get-AllControls $script:Win
    # Fenetre
    $script:Win.FindName("BtnClose").Add_Click({ $script:Win.Close() })
    $script:Win.FindName("BtnMin").Add_Click({   $script:Win.WindowState = "Minimized" })
    $script:Win.FindName("TitleBar").Add_MouseLeftButtonDown({
        param($s,$e); try { $script:Win.DragMove() } catch {}
    })
    $script:Win.FindName("BtnClose").Add_MouseEnter({ $script:Win.FindName("BtnClose").Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#EF4444") })
    $script:Win.FindName("BtnClose").Add_MouseLeave({ $script:Win.FindName("BtnClose").Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#94A3B8") })

    # Modules
    Wire-System
    Wire-Bloat
    Wire-Install
    Wire-Network
    Wire-Clean
    Wire-Security
    Wire-Bench
    Wire-Gaming
    Wire-Drivers
    Wire-Repair
    Wire-Dependencies
    Wire-Software

    # Chargement initial
    Run-BG { Load-System }

    # Resultats dependances deja scannees pendant le splash
    if ($script:DepResults.Count -gt 0) {
        foreach ($dep in $script:DepList) {
            $res = $script:DepResults[$dep.Id]
            if ($res) { Update-DepGauge $dep.Id $res.OK $res.Version }
        }
        Update-HealthScore
    }
})

# --------------------------------------------------------------
#  LANCEMENT
# --------------------------------------------------------------
[void]$script:Win.ShowDialog()
# Already appended - this won't run. See below.
