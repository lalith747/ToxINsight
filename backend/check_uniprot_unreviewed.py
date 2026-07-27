import requests

queries = {
    "Peptidase S1": 'taxonomy_name:serpentes AND family:"peptidase S1 family" AND (cc_tissue_specificity:venom OR cc_scl_term:nematocyst)',
    "Peptidase M1": 'taxonomy_name:serpentes AND family:"peptidase M1 family"',
    "Venom Metalloproteinase (M12B)": 'taxonomy_name:serpentes AND family:"venom metalloproteinase (M12B) family" AND (cc_tissue_specificity:venom OR cc_scl_term:nematocyst)'
}

print("Unreviewed counts in UniProt by query:")
for name, q in queries.items():
    unreviewed_q = f"({q}) AND reviewed:false"
    resp = requests.get("https://rest.uniprot.org/uniprotkb/search", params={"query": unreviewed_q, "size": 0})
    count = resp.headers.get("x-total-results", "0")
    print(f"{name}: {count}")

