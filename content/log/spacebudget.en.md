+++
title = "spacebudget: my first end-to-end program"
date = 2026-12-01T20:32:00Z
summary = "A bucket-based budget tracker for the terminal, written in Python: two big functions full of nested if/else, a money formatter that ended up everywhere, and a lot of pseudocode first."
tags = ["Mission", "Python"]
+++

spacebudget is the first program I ever shipped. My AP CSP quiz came before it, but that was written to fill a requirement, and this was the first one I built just to learn programming. I never really used it myself, but it's fully usable.

I wrote it in the summer of 2024, around July or August, a couple of months after my AP Computer Science Principles exam, and finished it quickly.

A few months later I wanted it on GitHub, and the version there now is from June 2025, when I refactored it with what I knew then and replaced the old history with it, but an older copy shows the refactor mostly reworded the prompts, so the logic and the bugs below are the original ones.

It's a budget tracker for the terminal: you split your money into named buckets (Rent, Groceries, Savings, whatever you want), log income and expenses against them, and everything gets saved to a JSON file.

It's really simple, and looking back, it's basically a very barebones state machine: one loop, a numbered menu, and a lot of nested if/else deciding what happens next.

## The shape of it

The whole program is three functions, plus a fourth tiny one I'll get to. `main()` just calls the other two in order:

```python {file="spacebudget.py"}
def main():
    data = load_or_create()
    tx_logger(data)
```

The data is one dictionary (my version of a struct), and it starts out empty: a starting balance, the buckets and the transactions.

```python {file="spacebudget.py"}
    data = {
        "starting_balance": 0,
        "buckets": {},
        "transactions": []
    }
```

## Loading or creating

`load_or_create()` tries to open `spacebudget.json`. On the very first run it isn't there, so the first thing you see is "file not found", which is actually what you want. Then it turns into a small question game: how much money do you want to track in total, how many buckets do you want, what's each one called, and how much goes into each.

That last part is for when you already had some kind of tracking system before and want to carry it over. A bucket can't get more than what's left of the total, a blank name becomes "All", and once every bucket is filled, the file gets written and the program moves on.

## The main loop

`tx_logger()` is the meat and potatoes. It's a `while True` loop that prints the menu, reads a number into `main_question`, and branches on it. That number is the whole state machine.

The features I wanted were adding a transaction, viewing them all, help and quit, and later I added managing buckets (create, rename, show balances, move money between them, delete) and editing a transaction's timestamp. Every option that changes something saves the file straight away.

There are two kinds of records. A transaction is income or an expense against a bucket. A log was meant to be the equivalent of a comment, a note filed under a bucket, with a subject and a body (it still asks for an amount, though).

## Pseudocode first

What I remember most vividly about writing this is that most of my time wasn't spent writing Python. I'd write pseudo-Python in comments, run through the flow in my head to make sure it was logically sound, change it when something felt weird, and only then write the real code under it.

When I got stuck, I'd paste it into a really old version of ChatGPT to get some semblance of a correction.

I went all the way down to the bottom of the logic before implementing anything, and removed the redundant comments afterwards, but plenty of them are still in there. This is the expense branch, comments and all:

```python {file="spacebudget.py"}
                        if tx_amount > data["buckets"][chosen_tx_bucket]:
                            
                            # if expense is over the bucket amount then allow it but print warning saying that before and after (are you sure)
                            print(f"The amount you inputted (${format_money(tx_amount)}) is higher than what's in the bucket.\n")
                            confirm = input("Are you sure you want to proceed? y/n: ").strip().lower()
                            if confirm != "y":
                                continue
                            
                            # then print "youve gone overboard by $x, create a new transaction from another bucket or update your income."
```

## The money formatter

The fourth function is two lines long, and it's the one I'm weirdly proud of:

```python {file="spacebudget.py"}
def format_money(value):
    return f"{int(value)}" if value == int(value) else f"{value:.2f}"
```

Every amount comes in through `float()`, and floats print badly: 500 comes out as `500.0`, and something like 0.1 + 0.2 comes out as `0.30000000000000004`.

I added `format_money()` to fix a bug like that (I honestly don't remember the exact one anymore), and from then on I used it everywhere a dollar amount gets printed or saved. Whole numbers come out bare, everything else gets two decimals.

## Reading it again

Reading it again now, a few bugs jump out, and I kind of love them:

- The help menu never helps. `help_what_exactly != 1 or 2 or 3 or 4 or 5 or 6` is always true in Python, because `or 2` on its own is truthy, so every choice gets "Invalid input".
- The overspending warning crashes the program. It prints `${-format_money(total_balance)}`, which puts a minus sign in front of a string, so the moment your total actually goes negative, you get a `TypeError` instead of a warning.
- A bucket can only be deleted if it still has money in it. The delete code sits inside the `if` that asks "are you sure?", so an empty bucket just never gets deleted.

It's [on GitHub](https://github.com/spaceadler/spacebudget). A cleanup in August 2026 fixed the same `or` mistake in three other places (`tx_type == "income" or "in"` and friends, which made every transaction count as income), but these three are still in there.
