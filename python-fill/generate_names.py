import random

#lists for randomization
first_names = [
    "julius", "marco", "janne", "ada", "leon", "freja", "oscar",
    "elsa", "felix", "nora", "alfred", "ingrid", "simon", "maja",
    "theo", "astrid", "otto", "klara", "hugo", "saga",
]

last_names = [
    "caesar", "polo", "guillou", "lindgren", "bergman", "curie",
    "tesla", "darwin", "lovelace", "borg", "strindberg", "hansen",
    "andersson", "lund", "holmes", "sundberg", "nyström", "ek",
    "wallace", "dahl",
]
adjektiv = [
    "kunniga",
    "accepterande",
    "ambitiösa",
    "atletiska",
    "besvärliga",
    "skrytsamma",
    "djärva",
    "bossiga",
    "lugna",
    "försiktiga",
    "slarviga",
    "omtänksamma",
    "glada",
    "medkännande",
    "komplexa",
    "inbilska",
    "självsäkra",
    "kooperativa",
    "kreativa",
    "nyfikna",
    "krävande",
    "obehagliga",
    "missnöjda",
    "ivriga",
    "effektiva",
    "energiska",
    "upphetsade",
    "rättvisa",
    "trogna",
    "förlåtande",
    "vänliga",
    "underbara",
    "nåderika",
    "vresiga",
    "stiliga",
    "lyckliga",
    "hjälpsamma",
    "ödmjuka",
    "humoristiska",
    "fantasifulla",
    "impulsiva",
    "självständiga",
    "svartsjuka",
    "dömande",
    "angelägna",
    "snälla",
    "lata",
    "sorglösa",
    "sympatiska",
    "livliga",
    "kärleksfulla",
    "manipulativa",
    "materialistiska",
    "melankoliska",
    "röriga",
    "busiga",
    "arroganta",
    "tråkiga",
    "klängiga",
    "fega",
    "bedrägliga",
    "oärliga",
    "kinkiga",
    "giriga",
    "hårda",
    "otåliga",
    "lynniga",
    "trångsynta",
    "överkritiska",
    "oförskämda",
    "älskade",
    "uttrycksfulla",
    "heroiska",
    "godhjärtade",
    "optimistiska",
    "fredliga",
    "fantastiska",
    "värdefulla",
    "resursstarka",
    "mångsidiga",
    "entusiastiska",
    "sprudlande",
    "proaktiva",
    "rationella",
    "självdisciplinerade",
    "intelligenta",
    "uppfinningsrika",
    "förvånade",
    "oroliga",
    "kyliga",
    "blyga",
    "modiga",
    "muntra",
    "förskräckta",
    "pessimistiska",
    "festliga",
    "trötta",
    "motvilliga",
    "stolta",
    "konstnärliga",
    "tacksamma",
    "flexibla",
    "lysande",
    "lycksaliga",
    "storhjärtade",
    "dynamiska",
    "diskreta",
    "lågmälda",
    "detaljerade",
]


# set up some stuff
unique_names = set()

while len(unique_names) < 100:
  name = " ".join([random.choice(first_names), random.choice(last_names)])
  unique_names.add(name)

l_unique_names= list(unique_names)
#ugly haha
if len(l_unique_names) % 2 != 0:
  l_unique_names.pop() # stupid haha

# create users and authors by splitting unique names in half
mid = len(l_unique_names) // 2
users = l_unique_names[:mid]
authors = l_unique_names[mid:]

# create test database info
def gen_customers(names: list, limit: int):
  for i in range(limit):
    currname = names[i]
    email = currname.replace(' ', '@') + '.se'
    print(f'INSERT INTO kunder (namn, email) VALUES ("{currname}", "{email}");')
    #lätt att glömma bort att f-strings finns ibland
    
def gen_books(names: list, limit: int):
  cents = [90,67,69]
  isbn = set()
  while len(isbn) <= limit:
    b = '979' + str(random.randrange(111111111, 1000000000)) + 'X'
    isbn.add(b)
  isbn = list(isbn)
  for i in range(limit):
    icbm = isbn[i]
    author = random.choice(names) # samma författare flera gånger potentially
    price = f"{str(random.randint(1,5))}99.{random.choice(cents)}"
    desc = "lorem ipsum"
    genre = "fantasy"
    title = f"{random.choice(first_names)}s {random.choice(adjektiv)} äventyr"
    lagerstatus = random.randrange(6)
    bigstring = f'''INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning) 
    VALUES (
    "{icbm}",
    "{title}",
    "{author}",
    "{genre}",
    {price},
    {lagerstatus},
    "{desc}");'''
    print(bigstring)

if __name__ == "__main__":
  gen_customers(users, 20)
  gen_books(authors, 20)
