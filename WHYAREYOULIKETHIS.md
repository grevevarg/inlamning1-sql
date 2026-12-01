FÖR ATT FUCKING MYSQL INTE ÄR IDEMPOTENT >:(

Så istället så skriver jag varje transaktion som en egen fil.

Om jag istället har en monlitisk fil så riskerar den att göra massa grejer som jag glömt bort att jag skrev.
</br>Eller så kommer jag behöva hålla på och ändra och kommentera ut block för att få grejer att funka.

Detta sättet att jobba känns mindre som att jonglera med handgranater.
