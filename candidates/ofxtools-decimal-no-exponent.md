Write decimals without an exponent

(Text for the user to rewrite in their own words. See PROGRESS.md, "Only the user can do".)

Very small amounts, and zeros with many decimals, are written in scientific notation:

    Decimal().unconvert(decimal.Decimal("0.00000001"))   # '1E-8'
    Decimal().unconvert(decimal.Decimal("0.00000000"))   # '0E-8'

OFX amounts are a sign, digits and one decimal separator (AmountType and QuantityType in OFX_Common.xsd), so other
software may reject the file. It happens to UNITS of small crypto holdings, for example. `format(value, "f")` writes all digits.
