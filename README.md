# RA2_1_Ac1 - Formularis i navegació en Flutter

**Autor:** Joel Roca AKA fr3g0nas

Pràctica de Programació de Dispositius Mòbils (curs 2026-2027).

## Què fa

- **Pantalla 1 (`lib/pantalles/pantalla_formulari.dart`):** formulari amb Nom,
  Correu electrònic, un `Checkbox` de termes i condicions i un `DropdownButton`
  per triar la ciutat. En prémer *Enviar* valida les dades i navega a la
  pantalla 2.
- **Pantalla 2 (`lib/pantalles/pantalla_resum.dart`):** mostra les dades
  rebudes i retorna un valor a la pantalla 1 amb `Navigator.pop`
  (*Confirmar* → `OK-CIUTAT: nom confirmat`, *Cancel·lar* → `CANCEL·LAT`).

## Executar

```bash
flutter pub get
flutter run
```

## Proves

```bash
flutter test
```
