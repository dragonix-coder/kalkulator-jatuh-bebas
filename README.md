# Free Fall Calculator (x86-64 Assembly)

Free Fall Calculator is a small program written in pure x86-64 assembly (NASM) for Linux. You type a number of seconds (1 to 99), and it prints a table showing how fast an object is falling and how far it has dropped each second, using the classic physics formulas v = g × t and h = ½ × g × t². It uses no libc, just raw Linux syscalls, and does all its math with whole numbers by multiplying everything by 10 (fixed-point). I built it as a beginner-friendly way to learn physics, basic math, and how a CPU really works.

## Example

Type `3` and you get:

```
t = 1 s | v = 9.8 m/s | h = 4.9 m
t = 2 s | v = 19.6 m/s | h = 19.6 m
t = 3 s | v = 29.4 m/s | h = 44.1 m
```

## The physics and math

- Gravity: g = 9.8 m/s²
- Speed: v = g × t
- Distance fallen: h = ½ × g × t²
- The CPU can't store decimals in normal registers, so the program multiplies by 10: `v10 = 98 × t` and `h10 = 49 × t × t`. Then it divides by 10 to show one decimal place.

## How the program works

![Flowchart of the program](docs/flowchart.png)

## Build and run

You need NASM (`sudo apt install nasm` on Ubuntu/Mint, `sudo dnf install nasm` on Fedora/CentOS).

```bash
nasm -f elf64 jatuh-bebas.asm -o jatuh-bebas.o
ld jatuh-bebas.o -o jatuh-bebas
./jatuh-bebas
```

## Install (no NASM needed)

Download the `.tar.gz` file from the Releases page, then:

```bash
tar xzf jatuh-bebas-v1.0.0-linux-x86_64.tar.gz
sudo install -m 755 jatuh-bebas /usr/local/bin/jatuh-bebas
jatuh-bebas
```

To remove it:

```bash
sudo rm /usr/local/bin/jatuh-bebas
```

If you only ran it from the download folder, just delete the files there instead:

```bash
rm jatuh-bebas jatuh-bebas-v1.0.0-linux-x86_64.tar.gz
```

## Requirements

- Linux 64-bit on an x86-64 CPU (Intel or AMD)
- Tested on Linux Mint. It should also work on Ubuntu, Fedora, and CentOS.
- Windows works through WSL2.

## Limits

- Input must be a whole number from 1 to 99.
- Only whole seconds are used. Anything typed after the number (like `,5`) is ignored.
- Air resistance is ignored, and g is fixed at 9.8.
- Results show one decimal place.
