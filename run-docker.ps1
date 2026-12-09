param(
    [string]$ContainerName = 'movie-sql-lab',
    [string]$Image = 'mysql:8.4'
)

$ErrorActionPreference = 'Stop'
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$resultsDir = Join-Path $root 'results'
$resultsFile = Join-Path $resultsDir 'mysql-results.txt'

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'docker 명령을 찾을 수 없습니다. Docker Desktop을 설치/실행하세요.'
}

docker info --format '{{.ServerVersion}}' *> $null
if ($LASTEXITCODE -ne 0) {
    throw 'Docker 엔진에 연결할 수 없습니다. Docker Desktop이 완전히 시작된 뒤 다시 실행하세요.'
}

$existing = docker ps -a --filter "name=^/${ContainerName}$" --format '{{.Names}}'
if ($existing -ne $ContainerName) {
    docker run --detach --rm --name $ContainerName --env MYSQL_ALLOW_EMPTY_PASSWORD=yes $Image | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'MySQL 컨테이너 생성 실패' }
} else {
    $running = docker ps --filter "name=^/${ContainerName}$" --format '{{.Names}}'
    if ($running -ne $ContainerName) {
        docker start $ContainerName | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'MySQL 컨테이너 시작 실패' }
    }
}

$ready = $false
for ($attempt = 1; $attempt -le 60; $attempt++) {
    docker exec $ContainerName mysqladmin ping --user=root --silent *> $null
    if ($LASTEXITCODE -eq 0) { $ready = $true; break }
    Start-Sleep -Seconds 2
}
if (-not $ready) { throw '2분 안에 MySQL 서버가 준비되지 않았습니다.' }

New-Item -ItemType Directory -Path $resultsDir -Force | Out-Null
$paths = @('01_schema.sql', '02_seed.sql', '03_queries.sql') |
    ForEach-Object { Join-Path $root $_ }
$sql = ($paths | ForEach-Object { Get-Content -LiteralPath $_ -Raw -Encoding UTF8 }) -join "`n"

$output = $sql | docker exec --interactive $ContainerName mysql `
    --user=root --default-character-set=utf8mb4 --table --verbose --show-warnings `
    2>&1
$mysqlExitCode = $LASTEXITCODE
$output | Out-File -FilePath $resultsFile -Encoding UTF8
$output | Write-Output
if ($mysqlExitCode -ne 0) { throw "MySQL 실행 실패. 출력 확인: $resultsFile" }

Write-Host "실행 결과 저장: $resultsFile"
Write-Host "컨테이너 종료: docker stop $ContainerName"
