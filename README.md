# UHDCA

UHDCA is an HDCA accelerator designed for the Kria KV260 AI kit.

## Code

- HDL sources are in `HDL/`.
- Vivado scripts are in the repository root: `UHDC.tcl`, `UHDC_Top.tcl`.

## Paper (LASCAS 2026)

This repository is associated with the paper:

- Mohsen Asghari, Sébastien Le Beux, Ron Mankarious, *Lightweight yet Powerful: Optimized Tightly Coupled Hyperdimensional Computing Accelerators*, LASCAS 2026.

If you include the paper PDF in this repository, you can link it here, for example:

- `paper/paper_143.pdf`

### BibTeX (update fields if needed)

```bibtex
@inproceedings{asghari2026uhdca,
  title     = {Lightweight yet Powerful: Optimized Tightly Coupled Hyperdimensional Computing Accelerators},
  author    = {Asghari, Mohsen and Le Beux, S{'e}bastien and Mankarious, Ron},
  booktitle = {IEEE Latin American Symposium on Circuits and Systems (LASCAS)},
  year      = {2026}
}
```

## Getting started

First, clone the repository:

```bash
git clone git@github.com:sampp098/UHDCA.git
cd UHDCA
```

Then, in Vivado:

1. Create a project for your target board (e.g., KV260).
2. Import all the RTL files in the `HDL/` folder.
3. From the repository root (same folder where the `.tcl` scripts are), run:

```tcl
source ./UHDC.tcl
source ./UHDC_Top.tcl
```

## Notes

- On Windows you may see LF/CRLF warnings; they are line-ending conversion notices and usually do not affect synthesis.
