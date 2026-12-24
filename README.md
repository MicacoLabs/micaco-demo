# micaco-demo
A small demo project for Micaco

A trial for the hero's viewer check: sample output, not the real hero. Three forms of the same block follow.

## A: the specified block

<picture>
  <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: dark)" srcset="docs/media/hero-dark-still.svg">
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/media/hero-light-still.svg">
  <source media="(prefers-color-scheme: dark)" srcset="docs/media/hero-dark.svg">
  <img src="docs/media/hero-light.svg" alt="A: the specified block.">
</picture>

## B: colour scheme only

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/media/hero-dark.svg">
  <img src="docs/media/hero-light.svg" alt="B: colour scheme only.">
</picture>

## C: colour scheme named first in every source

<picture>
  <source media="(prefers-color-scheme: dark) and (prefers-reduced-motion: reduce)" srcset="docs/media/hero-dark-still.svg">
  <source media="(prefers-color-scheme: light) and (prefers-reduced-motion: reduce)" srcset="docs/media/hero-light-still.svg">
  <source media="(prefers-color-scheme: dark)" srcset="docs/media/hero-dark.svg">
  <img src="docs/media/hero-light.svg" alt="C: colour scheme named first in every source.">
</picture>
