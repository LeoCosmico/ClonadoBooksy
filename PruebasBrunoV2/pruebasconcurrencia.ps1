Add-Type -AssemblyName System.Net.Http

[System.Net.ServicePointManager]::DefaultConnectionLimit = 20

$client = New-Object System.Net.Http.HttpClient
$url = "http://localhost:5000/api/buyer/confirm-purchase"

$body = @{
    email = "warimare21@est.ucab.edu.ve"
    bookId = 15936
} | ConvertTo-Json -Compress

$peticiones = 1..10 | ForEach-Object {
    $content = [System.Net.Http.StringContent]::new(
        $body,
        [System.Text.Encoding]::UTF8,
        "application/json"
    )

    [PSCustomObject]@{
        Peticion = $_
        Tarea = $client.PostAsync($url, $content)
    }
}

$resultados = foreach ($p in $peticiones) {
    try {
        $respuesta = $p.Tarea.GetAwaiter().GetResult()

        [PSCustomObject]@{
            Peticion = $p.Peticion
            Estado = [int]$respuesta.StatusCode
            Respuesta = $respuesta.Content.ReadAsStringAsync().GetAwaiter().GetResult()
        }
    }
    catch {
        [PSCustomObject]@{
            Peticion = $p.Peticion
            Estado = "ERROR"
            Respuesta = $_.Exception.Message
        }
    }
}

$resultados | Format-Table -AutoSize -Wrap

Write-Host "`nRESUMEN DE PRUEBAS DE CONCURRENCIA"
Write-Host "Total: $($resultados.Count)"
Write-Host "HTTP 200: $(@($resultados | Where-Object {$_.Estado -eq 200}).Count)"
Write-Host "HTTP 500: $(@($resultados | Where-Object {$_.Estado -eq 500}).Count)"

$client.Dispose()