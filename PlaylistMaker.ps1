##PlaylistMaker by The HOT Dogs 2026

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName PresentationCore, PresentationFramework, WindowsBase

$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Playlist Maker" Height="720" Width="1200" WindowStartupLocation="CenterScreen">
  <Grid Margin="12">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <Border Grid.Row="0" Padding="10" CornerRadius="8" Background="#F3F4F6" BorderBrush="#E5E7EB" BorderThickness="1">
      <Grid>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="Auto"/>
        </Grid.ColumnDefinitions>
        
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Grid.Column="0">
          <TextBlock Text="Target length (minutes):" Margin="0,0,8,0" VerticalAlignment="Center"/>
          <TextBox Name="TargetMinutesText" Width="70" Text="45" Margin="0,0,18,0"/>

          <TextBlock Text="Max songs:" Margin="0,0,8,0" VerticalAlignment="Center"/>
          <TextBox Name="MaxSongsText" Width="70" Text="50" Margin="0,0,18,0"/>

          <TextBlock Text="Target mode:" Margin="0,0,8,0" VerticalAlignment="Center"/>
          <ComboBox Name="TargetModeCombo" Width="165" SelectedIndex="0" Margin="0,0,18,0">
            <ComboBoxItem Content="Closest under"/>
            <ComboBoxItem Content="Closest (over/under)"/>
            <ComboBoxItem Content="Best effort (multi-try)"/>
          </ComboBox>

          <CheckBox Name="BalanceStylesCheck" Content="Balance genres (avoid same genre back-to-back)" IsChecked="True" Margin="0,0,18,0"/>
          <CheckBox Name="AllowOverfillCheck" Content="Allow exceed target by one song" IsChecked="True"/>
        </StackPanel>

        <StackPanel Orientation="Horizontal" Grid.Column="1" HorizontalAlignment="Right">
          <Button Name="GenerateBtn" Content="Generate" Padding="16,8" Margin="0,0,8,0"/>
          <Button Name="ExportBtn" Content="Export .m3u" Padding="16,8" IsEnabled="False" Margin="0,0,8,0"/>
          <Button Name="ClearBtn" Content="Clear output" Padding="16,8"/>
        </StackPanel>
      </Grid>
    </Border>

    <Grid Grid.Row="1" Margin="0,12,0,12">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="3*"/>
        <ColumnDefinition Width="2*"/>
      </Grid.ColumnDefinitions>

      <DockPanel Grid.Column="0" LastChildFill="True">
        <Border DockPanel.Dock="Top" Padding="10" CornerRadius="8" Background="#FFFFFF" BorderBrush="#E5E7EB" BorderThickness="1" Margin="0,0,0,10">
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="Songs (Title, Artist, Album, Year, Genre, BPM, Length, FilePath)" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock Name="SongCountText" Text="0 songs" Foreground="#6B7280" Margin="12,0,0,0" VerticalAlignment="Center"/>
            <TextBlock Text="|" Foreground="#9CA3AF" Margin="12,0,0,0" VerticalAlignment="Center"/>
            <Button Name="ImportCsvBtn" Content="Import CSV" Padding="10,6" Margin="12,0,0,0"/>
            <Button Name="ExportCsvBtn" Content="Export CSV" Padding="10,6" Margin="8,0,0,0"/>
            <Button Name="ImportFolderBtn" Content="Import Folder" Padding="10,6" Margin="8,0,0,0"/>
            <TextBlock Text="CSV columns: title,artist,album,year,genre,bpm,length,path (length: mm:ss or seconds)" Foreground="#6B7280" Margin="12,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
        </Border>

        <DataGrid Name="SongsGrid" AutoGenerateColumns="False" CanUserAddRows="True" CanUserDeleteRows="True"
                  HeadersVisibility="Column" GridLinesVisibility="Horizontal" RowHeaderWidth="0"
                  BorderBrush="#E5E7EB" BorderThickness="1" Background="#FFFFFF">
          <DataGrid.Columns>
            <DataGridTextColumn Header="Title" Binding="{Binding Title}" Width="2*"/>
            <DataGridTextColumn Header="Artist" Binding="{Binding Artist}" Width="1.3*"/>
            <DataGridTextColumn Header="Album" Binding="{Binding Album}" Width="1.3*"/>
            <DataGridTextColumn Header="Year" Binding="{Binding Year}" Width="80"/>
            <DataGridTextColumn Header="Genre" Binding="{Binding Genre}" Width="*"/>
            <DataGridTextColumn Header="BPM" Binding="{Binding Bpm}" Width="*"/>
            <DataGridTextColumn Header="Length" Binding="{Binding LengthText}" Width="120"/>
            <DataGridTextColumn Header="FilePath" Binding="{Binding FilePath}" Width="2*"/>
          </DataGrid.Columns>
        </DataGrid>
      </DockPanel>

      <DockPanel Grid.Column="1" Margin="12,0,0,0" LastChildFill="True">
        <Border DockPanel.Dock="Top" Padding="10" CornerRadius="8" Background="#FFFFFF" BorderBrush="#E5E7EB" BorderThickness="1" Margin="0,0,0,10">
          <StackPanel>
            <TextBlock Text="Generated playlist" FontWeight="SemiBold"/>                   
            <TextBlock Name="SummaryText" Text="" Foreground="#6B7280" Margin="0,4,0,0"/>
            <TextBlock Text="Genre weights (optional, one per line: Genre=Weight)" Foreground="#6B7280" Margin="0,10,0,4"/>
            <TextBox Name="GenreWeightsText" Height="90" AcceptsReturn="True" VerticalScrollBarVisibility="Auto" Text="Pop=1&#x0a;Rock=1"/>
          </StackPanel>
        </Border>

        <Border Padding="10" CornerRadius="8" Background="#FFFFFF" BorderBrush="#E5E7EB" BorderThickness="1">
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <TextBox Name="OutputText" IsReadOnly="True" Background="Transparent" BorderThickness="0"/>
          </ScrollViewer>
        </Border>
      </DockPanel>
    </Grid>

    <Border Grid.Row="2" Padding="10" CornerRadius="8" Background="#FEFCE8" BorderBrush="#FDE68A" BorderThickness="1">
      <TextBlock Foreground="#854D0E">
        Tips: Enter length as mm:ss (e.g. 3:45) or seconds (e.g. 225). Use genre to group songs (Pop, Rock, etc.).
      </TextBlock>
    </Border>
  </Grid>
</Window>
"@

function ConvertFrom-Xaml {
  param([Parameter(Mandatory)][string]$Xaml)
  $reader = New-Object System.Xml.XmlNodeReader ([xml]$Xaml)
  return [Windows.Markup.XamlReader]::Load($reader)
}

function Coalesce-String {
  param(
    [object]$Value,
    [string]$Default = ''
  )
  if ($null -eq $Value) { return $Default }
  return [string]$Value
}

function Parse-LengthSeconds {
  param([Parameter(Mandatory)][string]$Text)
  $t = (Coalesce-String -Value $Text -Default '').Trim()
  if ([string]::IsNullOrWhiteSpace($t)) { return $null }
  if ($t -match '^\d+$') { return [int]$t }
  if ($t -match '^(?<m>\d+)\s*:\s*(?<s>\d{1,2})$') {
    return ([int]$Matches.m * 60) + [int]$Matches.s
  }
  return $null
}

function Format-Length {
  param([Parameter(Mandatory)][int]$Seconds)
  $m = [Math]::Floor($Seconds / 60)
  $s = $Seconds % 60
  return ('{0}:{1:00}' -f $m, $s)
}

function New-SongObject {
  param(
    [string]$Title,
    [string]$Artist,
    [string]$Album,
    [string]$Year,
    [string]$Genre,
    [string]$Bpm,
    [string]$LengthText,
    [string]$FilePath
  )
  [pscustomobject]@{
    Title      = $Title
    Artist     = $Artist
    Album      = $Album
    Year       = $Year
    Genre      = $Genre
    Bpm        = $Bpm
    LengthText = $LengthText
    FilePath   = $FilePath
  }
}

function Get-ValidatedSongs {
  param([Parameter(Mandatory)]$Items)
  $songs = @()
  $errors = New-Object System.Collections.Generic.List[string]

  $i = 0
  foreach ($row in $Items) {
    $i++
    if ($null -eq $row) { continue }
    if (-not $row.PSObject.Properties.Match('Title')) { continue }
    $title = (Coalesce-String -Value $row.Title -Default '').Trim()
    $artist = (Coalesce-String -Value $row.Artist -Default '').Trim()
    $album = (Coalesce-String -Value $row.Album -Default '').Trim()
    $year = (Coalesce-String -Value $row.Year -Default '').Trim()
    $genre = (Coalesce-String -Value $row.Genre -Default '').Trim()
    if ([string]::IsNullOrWhiteSpace($genre)) { $genre = (Coalesce-String -Value $row.Style -Default '').Trim() } # backward compat
    $bpm = (Coalesce-String -Value $row.Bpm -Default '').Trim()
    $lenText = (Coalesce-String -Value $row.LengthText -Default '').Trim()
    $path = (Coalesce-String -Value $row.FilePath -Default '').Trim()

    if ([string]::IsNullOrWhiteSpace($title) -and [string]::IsNullOrWhiteSpace($artist) -and [string]::IsNullOrWhiteSpace($album) -and [string]::IsNullOrWhiteSpace($year) -and [string]::IsNullOrWhiteSpace($genre) -and [string]::IsNullOrWhiteSpace($bpm) -and [string]::IsNullOrWhiteSpace($lenText) -and [string]::IsNullOrWhiteSpace($path)) {
      continue
    }

    if ([string]::IsNullOrWhiteSpace($title)) { $errors.Add("Row ${i}: Missing title.") | Out-Null; continue }
    if ([string]::IsNullOrWhiteSpace($genre)) { $genre = 'Unknown' }
    if ([string]::IsNullOrWhiteSpace($bpm)) { $bpm = '0' }

    $secs = Parse-LengthSeconds -Text $lenText
    if ($null -eq $secs -or $secs -le 0) { $errors.Add("Row ${i}: Invalid length '$lenText'. Use mm:ss or seconds.") | Out-Null; continue }

    $songs += [pscustomobject]@{
      Title = $title
      Artist = $artist
      Album = $album
      Year = $year
      Genre = $genre
      Bpm = $bpm
      Seconds = [int]$secs
      FilePath = $path
    }
  }

  return [pscustomobject]@{
    Songs = $songs
    Errors = $errors
  }
}

function New-Playlist {
  param(
    [Parameter(Mandatory)]$Songs,
    [Parameter(Mandatory)][int]$TargetSeconds,
    [int]$MaxSongs = 50,
    [bool]$BalanceStyles = $true,
    [bool]$AllowOverfill = $true
  )
  $Songs = @($Songs)  # normalize to an array
  

  # Greedy + randomized pass with a small scoring function:
  # - Prefer songs that move toward target
  # - Penalize repeating the same style consecutively (when BalanceStyles)
  # - Stop when we hit/exceed target (optionally allow exceed by one song)

  $rand = [Random]::new()
  $pool = $Songs | Sort-Object { $rand.Next() }  # shuffle
  $picked = New-Object System.Collections.Generic.List[object]
  $total = 0
  $lastStyle = $null

  foreach ($song in $pool) {
    if ($picked.Count -ge $MaxSongs) { break }

    $would = $total + $song.Seconds
    if ($would -gt $TargetSeconds) {
      if (-not $AllowOverfill) { continue }
      if ($total -ge $TargetSeconds) { break }
    }

    if ($BalanceStyles -and $null -ne $lastStyle -and $song.Genre -eq $lastStyle) {
      # small chance to still take it if we're far from target
      $remaining = [Math]::Max(0, $TargetSeconds - $total)
      if ($remaining -gt 120 -and $rand.NextDouble() -lt 0.85) { continue }
    }

    $picked.Add($song) | Out-Null
    $total = $would
    $lastStyle = $song.Genre

    if ($total -ge $TargetSeconds) { break }
  }

  # If we didn't reach target, try a second pass allowing any style.
  if ($total -lt $TargetSeconds -and $picked.Count -lt $MaxSongs) {
    $pickedTitles = @{}; foreach ($s in $picked) { $pickedTitles[$s.Title] = $true }
    foreach ($song in ($Songs | Sort-Object { $rand.Next() })) {
      if ($picked.Count -ge $MaxSongs) { break }
      if ($pickedTitles.ContainsKey($song.Title)) { continue }
      $would = $total + $song.Seconds
      if (-not $AllowOverfill -and $would -gt $TargetSeconds) { continue }
      $picked.Add($song) | Out-Null
      $total = $would
      if ($total -ge $TargetSeconds) { break }
    }
  }

  return [pscustomobject]@{
    Songs = @($picked)
    TotalSeconds = [int]$total
  }
}

function Show-ErrorDialog {
  param([string]$Message, [string]$Title = 'Error')
  [System.Windows.MessageBox]::Show($Message, $Title, 'OK', 'Error') | Out-Null
}

function Parse-GenreWeights {
  param([string]$Text)
  $weights = @{}
  $raw = (Coalesce-String -Value $Text -Default '')
  foreach ($line in ($raw -split "`r?`n")) {
    $ln = $line.Trim()
    if ([string]::IsNullOrWhiteSpace($ln)) { continue }
    if ($ln.StartsWith('#')) { continue }
    $parts = $ln.Split('=', 2)
    if ($parts.Count -ne 2) { continue }
    $genre = $parts[0].Trim()
    $wText = $parts[1].Trim()
    if ([string]::IsNullOrWhiteSpace($genre)) { continue }
    $w = 0.0
    if (-not [double]::TryParse($wText, [ref]$w)) { continue }
    if ($w -le 0) { continue }
    $weights[$genre] = $w
  }
  return $weights
}

function Get-TargetMode {
  param($Combo)
  try {
    $idx = [int]$Combo.SelectedIndex
    if ($idx -lt 0) { return 'closest_under' }
    switch ($idx) {
      0 { return 'closest_under' }
      1 { return 'closest' }
      2 { return 'best_effort' }
      default { return 'closest_under' }
    }
  } catch {
    return 'closest_under'
  }
}

$window = ConvertFrom-Xaml -Xaml $xaml

$TargetMinutesText = $window.FindName('TargetMinutesText')
$MaxSongsText = $window.FindName('MaxSongsText')
$TargetModeCombo = $window.FindName('TargetModeCombo')
$BalanceStylesCheck = $window.FindName('BalanceStylesCheck')
$AllowOverfillCheck = $window.FindName('AllowOverfillCheck')
$GenerateBtn = $window.FindName('GenerateBtn')
$ExportBtn = $window.FindName('ExportBtn')
$ClearBtn = $window.FindName('ClearBtn')
$ImportCsvBtn = $window.FindName('ImportCsvBtn')
$ExportCsvBtn = $window.FindName('ExportCsvBtn')
$ImportFolderBtn = $window.FindName('ImportFolderBtn')
$SongsGrid = $window.FindName('SongsGrid')
$OutputText = $window.FindName('OutputText')
$SummaryText = $window.FindName('SummaryText')
$SongCountText = $window.FindName('SongCountText')
$GenreWeightsText = $window.FindName('GenreWeightsText')


$songList = New-Object System.Collections.ObjectModel.ObservableCollection[object]
$SongsGrid.ItemsSource = $songList


function Update-SongCount {
  $count = 0
  foreach ($it in @($songList)) {
    if ($null -eq $it) { continue }
    if (-not $it.PSObject.Properties.Match('Title')) { continue }  # <- add this

    $t = (Coalesce-String -Value $it.Title -Default '').Trim()
    if (-not [string]::IsNullOrWhiteSpace($t)) { $count++ }
  }
  $SongCountText.Text = "$count songs"
}


$SongsGrid.add_AddingNewItem({
  param($sender, $e)
  $e.NewItem = New-SongObject -Title '' -Artist '' -Album '' -Year '' -Genre '' -Bpm '' -LengthText '' -FilePath ''
})

$SongsGrid.add_RowEditEnding({
  Update-SongCount
})
$SongsGrid.add_LoadingRow({
  Update-SongCount
})

# Seed a few sample rows
$songList.Add((New-SongObject -Title 'Song A' -Artist 'Artist 1' -Album 'Album X' -Year '2020' -Genre 'Blues' -LengthText '3:20' -FilePath '')) | Out-Null
$songList.Add((New-SongObject -Title 'Song B' -Artist 'Artist 2' -Album 'Album Y' -Year '2021' -Genre 'Rock' -LengthText '4:05' -FilePath '')) | Out-Null
$songList.Add((New-SongObject -Title 'Song C' -Artist 'Artist 3' -Album 'Album Z' -Year '2020' -Genre 'Heavy' -LengthText '2:55' -FilePath '')) | Out-Null
Update-SongCount

$script:lastPlaylist = $null

$ClearBtn.Add_Click({
  $OutputText.Text = ''
  $SummaryText.Text = ''
  $ExportBtn.IsEnabled = $false
  $script:lastPlaylist = $null
})

$GenerateBtn.Add_Click({
  try {
    $targetMin = [int]((Coalesce-String -Value $TargetMinutesText.Text -Default '0').Trim())
    $maxSongs = [int]((Coalesce-String -Value $MaxSongsText.Text -Default '0').Trim())
    if ($targetMin -le 0) { throw "Target minutes must be > 0." }
    if ($maxSongs -le 0) { $maxSongs = 50 }

    $validated = Get-ValidatedSongs -Items $songList
    if ($validated.Errors.Count -gt 0) {
      Show-ErrorDialog -Title 'Song list errors' -Message ($validated.Errors -join "`n")
      return
    }
    if ($validated.Songs.Count -eq 0) {
      Show-ErrorDialog -Title 'No songs' -Message "Add at least one song."
      return
    }

    $balance = ($BalanceStylesCheck.IsChecked -eq $true)
    $overfill = ($AllowOverfillCheck.IsChecked -eq $true)
    $targetMode = Get-TargetMode -Combo $TargetModeCombo
    $styleWeights = Parse-GenreWeights -Text $GenreWeightsText.Text
    
    # Inline playlist generation to avoid PowerShell 5.1 argument binder issues.
    $songs = @($validated.Songs)
    $targetSeconds = [int]($targetMin * 60)

    function Score-StylePenalty {
      param([hashtable]$Counts, [hashtable]$Weights)
      if ($Weights.Count -eq 0) { return 0.0 }
      $total = 0
      foreach ($k in $Counts.Keys) { $total += [int]$Counts[$k] }
      if ($total -le 0) { return 0.0 }

      $sumW = 0.0
      foreach ($w in $Weights.Values) { $sumW += [double]$w }
      if ($sumW -le 0) { return 0.0 }

      $pen = 0.0
      foreach ($style in $Weights.Keys) {
        $desired = ([double]$Weights[$style]) / $sumW
        $actual = 0.0
        if ($Counts.ContainsKey($style)) { $actual = ([double]$Counts[$style]) / $total }
        $pen += [Math]::Abs($actual - $desired)
      }
      return $pen
    }

    function Build-PlaylistOnce {
      param(
        [array]$Songs,
        [int]$TargetSeconds,
        [int]$MaxSongs,
        [bool]$BalanceStyles,
        [bool]$AllowOverfill,
        [string]$TargetMode,
        [hashtable]$StyleWeights
      )

      $pool = if ($Songs.Count -gt 0) { $Songs | Get-Random -Count $Songs.Count } else { @() }
      $picked = New-Object System.Collections.Generic.List[object]
      $pickedTitles = @{}
      $styleCounts = @{}
      $lastStyle = $null
      $total = 0

      foreach ($song in $pool) {
        if ($picked.Count -ge $MaxSongs) { break }
        if ($null -eq $song) { continue }
        if (-not $song.PSObject.Properties.Match('Seconds')) { continue }
        if ($pickedTitles.ContainsKey($song.Title)) { continue }

        $secs = [int]$song.Seconds
        $would = $total + $secs

        if ($TargetMode -eq 'closest_under') {
          if ($would -gt $TargetSeconds) {
            if (-not $AllowOverfill) { continue }
            if ($total -ge $TargetSeconds) { break }
          }
        } else {
          # closest / best_effort allow both sides; use AllowOverfill as a soft stop after crossing once.
          if (-not $AllowOverfill -and $would -gt $TargetSeconds) { continue }
        }

        if ($BalanceStyles -and $null -ne $lastStyle -and ($song.Genre -eq $lastStyle)) {
          continue
        }

        $picked.Add($song) | Out-Null
        $pickedTitles[$song.Title] = $true
        $total = $would
        $lastStyle = $song.Genre

        if (-not $styleCounts.ContainsKey($song.Genre)) { $styleCounts[$song.Genre] = 0 }
        $styleCounts[$song.Genre] = [int]$styleCounts[$song.Genre] + 1

        if ($TargetMode -eq 'closest_under' -and $total -ge $TargetSeconds) { break }
        if ($TargetMode -ne 'closest_under' -and $total -ge $TargetSeconds -and $AllowOverfill) { break }
      }

      # Second pass to fill remaining (allow same-style back-to-back if needed).
      if ($total -lt $TargetSeconds -and $picked.Count -lt $MaxSongs) {
        foreach ($song in $pool) {
          if ($picked.Count -ge $MaxSongs) { break }
          if ($null -eq $song) { continue }
          if (-not $song.PSObject.Properties.Match('Seconds')) { continue }
          if ($pickedTitles.ContainsKey($song.Title)) { continue }

          $secs = [int]$song.Seconds
          $would = $total + $secs
          if (-not $AllowOverfill -and $would -gt $TargetSeconds) { continue }

          $picked.Add($song) | Out-Null
          $pickedTitles[$song.Title] = $true
          $total = $would
          $lastStyle = $song.Genre
          if (-not $styleCounts.ContainsKey($song.Genre)) { $styleCounts[$song.Genre] = 0 }
          $styleCounts[$song.Genre] = [int]$styleCounts[$song.Genre] + 1

          if ($total -ge $TargetSeconds) { break }
        }
      }

      $stylePenalty = Score-StylePenalty -Counts $styleCounts -Weights $StyleWeights
      return New-Object PSObject -Property @{
        Songs = $picked.ToArray()
        TotalSeconds = [int]$total
        StylePenalty = [double]$stylePenalty
      }
    }

    $iterations = if ($targetMode -eq 'best_effort') { 250 } else { 1 }
    $best = $null
    $bestScore = [double]::PositiveInfinity

    for ($it = 0; $it -lt $iterations; $it++) {
      $cand = Build-PlaylistOnce -Songs $songs -TargetSeconds $targetSeconds -MaxSongs $maxSongs `
        -BalanceStyles $balance -AllowOverfill $overfill -TargetMode $targetMode -StyleWeights $styleWeights

      $diff = [Math]::Abs($targetSeconds - [int]$cand.TotalSeconds)
      $over = [int]$cand.TotalSeconds - $targetSeconds

      $score = 0.0
      if ($targetMode -eq 'closest_under') {
        if ($cand.TotalSeconds -le $targetSeconds) {
          $score = ($targetSeconds - [int]$cand.TotalSeconds)
        } else {
          # AllowOverfill path: penalize going over heavily
          $score = 100000 + $over
        }
      } elseif ($targetMode -eq 'closest') {
        $score = $diff + (if ($over -gt 0) { 0.5 } else { 0.0 })
      } else {
        # best_effort: prioritize closeness, then style weights
        $score = $diff + (50.0 * [double]$cand.StylePenalty)
      }

      if ($score -lt $bestScore) {
        $bestScore = $score
        $best = $cand
        if ($bestScore -le 0 -and $targetMode -eq 'closest_under') { break }
      }
    }

    $playlist = $best

    $lines = New-Object System.Collections.Generic.List[string]
    $idx = 0
    foreach ($s in $playlist.Songs) {
      $idx++
      $title = (Coalesce-String -Value $s.Title -Default '').Trim()
      $artist = (Coalesce-String -Value $s.Artist -Default '').Trim()
      $name = if ([string]::IsNullOrWhiteSpace($artist)) { $title } else { "$title ($artist)" }
      ## $lines.Add(("{0,2}. {1}  [{2}]  {3}" -f $idx, $name, $s.Genre, $s.Bpm, (Format-Length -Seconds $s.Seconds))) | Out-Null
      $lines.Add(("{0,2}. {1}  [{2}]  {3}" -f $idx, $name, $s.Bpm, (Format-Length -Seconds $s.Seconds))) | Out-Null
    }

    $styleGroups = $playlist.Songs | Group-Object Genre | Sort-Object Count -Descending
    $styleSummary = ($styleGroups | ForEach-Object { "{0}={1}" -f $_.Name, $_.Count }) -join ', '

    $OutputText.Text = ($lines -join "`n")
    $SummaryText.Text = ("{0} songs, total {1} (genres: {2})" -f $playlist.Songs.Count, (Format-Length -Seconds $playlist.TotalSeconds), $styleSummary)
    $ExportBtn.IsEnabled = ($playlist.Songs.Count -gt 0)
    $script:lastPlaylist = $playlist
 

  } catch {
    $ex = $_.Exception
    Show-ErrorDialog -Message (
      $_.InvocationInfo.PositionMessage + "`n`n" +
      "Exception: " + $ex.GetType().FullName + "`n" +
      "Message: " + $ex.Message
    )
  }



})

function Import-CsvSongs {
  Add-Type -AssemblyName System.Windows.Forms
  $dlg = New-Object System.Windows.Forms.OpenFileDialog
  $dlg.Filter = 'CSV files (*.csv)|*.csv|All files (*.*)|*.*'
  $dlg.Multiselect = $false
  if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }

  try {
    $rows = Import-Csv -Path $dlg.FileName
    $songList.Clear()
    foreach ($r in $rows) {
      $t = if ($null -ne $r.title) { $r.title } else { $r.Title }
      $a = if ($null -ne $r.artist) { $r.artist } else { $r.Artist }
      $al = if ($null -ne $r.album) { $r.album } else { $r.Album }
      $y = if ($null -ne $r.year) { $r.year } else { $r.Year }
      $g = if ($null -ne $r.genre) { $r.genre } else { if ($null -ne $r.Genre) { $r.Genre } else { if ($null -ne $r.style) { $r.style } else { $r.Style } } }
      $b = if ($null -ne $r.bmp) { $r.bpm } else { $r.Bpm }
      $l = if ($null -ne $r.length) { $r.length } else { $r.Length }
      $p = if ($null -ne $r.path) { $r.path } else { if ($null -ne $r.filepath) { $r.filepath } else { $r.FilePath } }
      $songList.Add((New-SongObject -Title $t -Artist $a -Album $al -Year $y -Genre $g -Bpm $b -LengthText $l -FilePath $p)) | Out-Null
    }
    Update-SongCount
  } catch {
    Show-ErrorDialog -Title 'CSV import failed' -Message $_.Exception.Message
  }
}

function Export-CsvSongs {
  Add-Type -AssemblyName System.Windows.Forms
  $dlg = New-Object System.Windows.Forms.SaveFileDialog
  $dlg.Filter = 'CSV files (*.csv)|*.csv|All files (*.*)|*.*'
  $dlg.FileName = 'songs.csv'
  if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }

  try {
    #$items = @($SongsGrid.Items) | Where-Object { $_ -ne $null }
    $items = @($songList) | Where-Object { $_ -ne $null }
    $export = foreach ($it in $items) {
    if (-not $it.PSObject.Properties.Match('Title')) { continue }
      $t = (Coalesce-String -Value $it.Title -Default '').Trim()
      $a = (Coalesce-String -Value $it.Artist -Default '').Trim()
      $al = (Coalesce-String -Value $it.Album -Default '').Trim()
      $y = (Coalesce-String -Value $it.Year -Default '').Trim()
      $g = (Coalesce-String -Value $it.Genre -Default '').Trim()
      $b = (Coalesce-String -Value $it.Bpm -Default '').Trim()
      $l = (Coalesce-String -Value $it.LengthText -Default '').Trim()
      $p = (Coalesce-String -Value $it.FilePath -Default '').Trim()
      if ([string]::IsNullOrWhiteSpace($t) -and [string]::IsNullOrWhiteSpace($a) -and [string]::IsNullOrWhiteSpace($al) -and [string]::IsNullOrWhiteSpace($y) -and [string]::IsNullOrWhiteSpace($g) -and [string]::IsNullOrWhiteSpace($l) -and [string]::IsNullOrWhiteSpace($p)) {
        continue
      }
      [pscustomobject]@{ title = $t; artist = $a; album = $al; year = $y; genre = $g; bpm = $b; length = $l; path = $p }
    }
    $export | Export-Csv -Path $dlg.FileName -NoTypeInformation -Encoding UTF8
  } catch {
    Show-ErrorDialog -Title 'CSV export failed' -Message $_.Exception.Message
  }
}

function Import-FolderSongs {
  Add-Type -AssemblyName System.Windows.Forms
  $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
  $dlg.Description = 'Select a folder containing audio files'
  $dlg.ShowNewFolderButton = $false
  if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }

  try {
    $exts = @('.mp3', '.flac', '.wav', '.m4a', '.aac', '.ogg', '.wma')
    $files = Get-ChildItem -Path $dlg.SelectedPath -File -Recurse -ErrorAction Stop | Where-Object { $exts -contains $_.Extension.ToLowerInvariant() }

    $shell = New-Object -ComObject Shell.Application

    foreach ($f in $files) {
      $title = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
      $artist = ''
      $album = ''
      $year = ''
      $genre = ''
      $bpm = ''
      $lenText = ''

      try {
        $dir = $shell.Namespace($f.DirectoryName)
        if ($null -ne $dir) {
          $item = $dir.ParseName($f.Name)
          if ($null -ne $item) {
            $tMeta = $item.ExtendedProperty('System.Title')
            if ($null -ne $tMeta) { $title = (Coalesce-String -Value $tMeta -Default $title).Trim() }

            $aMeta = $item.ExtendedProperty('System.Music.Artist')
            if ($null -ne $aMeta) {
              if ($aMeta -is [System.Array]) { $artist = (($aMeta | Where-Object { $_ -ne $null }) -join ', ') }
              else { $artist = (Coalesce-String -Value $aMeta -Default '').Trim() }
            }

            $alMeta = $item.ExtendedProperty('System.Music.AlbumTitle')
            if ($null -ne $alMeta) { $album = (Coalesce-String -Value $alMeta -Default '').Trim() }

            $gMeta = $item.ExtendedProperty('System.Music.Genre')
            if ($null -ne $gMeta) {
              if ($gMeta -is [System.Array]) { $genre = (($gMeta | Where-Object { $_ -ne $null }) -join ', ') }
              else { $genre = (Coalesce-String -Value $gMeta -Default '').Trim() }
            }

            $bMeta = $item.ExtendedProperty('System.Music.BeatsPerMinute')
            if ($null -ne $bMeta) { $bpm = (Coalesce-String -Value $bMeta -Default '').Trim() }

            $yMeta = $item.ExtendedProperty('System.Media.Year')
            if ($null -ne $yMeta) { $year = (Coalesce-String -Value $yMeta -Default '').Trim() }

            $dur = $item.ExtendedProperty('System.Media.Duration')
            if ($null -ne $dur) {
              $ticks = [int64]$dur
              if ($ticks -gt 0) {
                $secs = [int][Math]::Round([TimeSpan]::FromTicks($ticks).TotalSeconds)
                if ($secs -gt 0) { $lenText = Format-Length -Seconds $secs }
              }
            }
          }
        }
      } catch {
        # Best-effort metadata; fall back to filename/path.
      }

      $gFinal = if ([string]::IsNullOrWhiteSpace($genre)) { 'Unknown' } else { $genre }
      $songList.Add((New-SongObject -Title $title -Artist $artist -Album $album -Year $year -Genre $gFinal -Bpm $bpm -LengthText $lenText -FilePath $f.FullName)) | Out-Null
    }
    Update-SongCount
  } catch {
    Show-ErrorDialog -Title 'Folder import failed' -Message $_.Exception.Message
  }
}

function Export-M3uPlaylist {
  param([Parameter(Mandatory)]$Playlist)

  Add-Type -AssemblyName System.Windows.Forms
  $dlg = New-Object System.Windows.Forms.SaveFileDialog
  $dlg.Filter = 'M3U playlist (*.m3u)|*.m3u|All files (*.*)|*.*'
  $dlg.FileName = 'playlist.m3u'
  if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }

  try {
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add('#EXTM3U') | Out-Null
    foreach ($s in $Playlist.Songs) {
      $artist = (Coalesce-String -Value $s.Artist -Default '').Trim()
      $title = (Coalesce-String -Value $s.Title -Default '').Trim()
      $display = if ([string]::IsNullOrWhiteSpace($artist)) { $title } else { "$artist - $title" }

      $lines.Add(("#EXTINF:{0},{1}" -f $s.Seconds, $display)) | Out-Null

      $p = (Coalesce-String -Value $s.FilePath -Default '').Trim()
      if (-not [string]::IsNullOrWhiteSpace($p)) {
        $lines.Add($p) | Out-Null
      } else {
        $lines.Add($title) | Out-Null
      }
    }
    Set-Content -Path $dlg.FileName -Value $lines -Encoding UTF8
  } catch {
    Show-ErrorDialog -Title 'M3U export failed' -Message $_.Exception.Message
  }
}

$ImportCsvBtn.Add_Click({ Import-CsvSongs })
$ExportCsvBtn.Add_Click({ Export-CsvSongs })
$ImportFolderBtn.Add_Click({ Import-FolderSongs })
$ExportBtn.Add_Click({
  if ($null -eq $script:lastPlaylist) { return }
  Export-M3uPlaylist -Playlist $script:lastPlaylist
})

$window.ShowDialog() | Out-Null
