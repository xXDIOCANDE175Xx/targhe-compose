# Ambiente di prova

Avvia su un PC l'intero sistema, costruito dai sorgenti, con MongoDB 3.2 e dati inventati. I cinque repository devono stare nella stessa cartella.

| Comando | Cosa fa |
|---|---|
| `./prova.sh su` | Costruisce e avvia tutto |
| `./prova.sh riempi 25000` | Aggiunge passaggi inventati all'archivio |
| `./prova.sh vuota` | Svuota l'archivio |
| `./prova.sh mongo 'db.datiPassaggiTarghe.count()'` | Esegue un comando in MongoDB |
| `./prova.sh dc logs -f` | Qualsiasi comando di `docker compose` |
| `./prova.sh giu` | Elimina contenitori, volumi, rete e immagini costruite |

`passaggi.csv` ha le stesse colonne del file delle telecamere. **Non mettere qui file reali**: contengono nomi e codici fiscali, e questo repository è pubblico.

Per una seconda copia in parallelo si cambiano nome e indirizzo, non le porte, perché le pagine cercano l'API sulla 5678:

```
PROVA=b BIND_IP=127.0.0.2 ./prova.sh su
```
