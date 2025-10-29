#!/usr/bin/env python3
import argparse

def main():
    parser = argparse.ArgumentParser(description="Extract gene_id and gene_name from GTF file")
    parser.add_argument("-i", "--input", required=True, help="Input GTF file")
    args = parser.parse_args()

    seen_genes = set()  # track gene_ids we've already printed

    with open(args.input) as f:
        print("gene_id\tgene_name")
        for line in f:
            if line.startswith("#"):
                continue
            cols = line.strip().split("\t")
            if len(cols) < 9:
                continue
            attributes = cols[8]

            # Find gene_id and gene_name from the attributes column
            gene_id = None
            gene_name = None
            for item in attributes.split(";"):
                item = item.strip()
                if item.startswith("gene_id"):
                    gene_id = item.split('"')[1]
                elif item.startswith("gene_name"):
                    gene_name = item.split('"')[1]

            # Skip duplicates
            if gene_id and gene_id not in seen_genes:
                seen_genes.add(gene_id)
                print(f"{gene_id}\t{gene_name if gene_name else 'NA'}")

if __name__ == "__main__":
    main()
