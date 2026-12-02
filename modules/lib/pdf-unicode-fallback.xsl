<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:fo="http://www.w3.org/1999/XSL/Format"
    xmlns:pdf="http://hxwd.org/lib/export/pdf"
    exclude-result-prefixes="xs pdf">

    <xsl:param name="retained" as="xs:string" select="''"/>

    <xsl:function name="pdf:hex" as="xs:string">
        <xsl:param name="codepoint" as="xs:integer"/>
        <xsl:variable name="digit" select="substring('0123456789ABCDEF', ($codepoint mod 16) + 1, 1)"/>
        <xsl:sequence select="if ($codepoint lt 16) then $digit else concat(pdf:hex($codepoint idiv 16), $digit)"/>
    </xsl:function>

    <xsl:template match="@*|node()">
        <xsl:copy>
            <xsl:apply-templates select="@*|node()"/>
        </xsl:copy>
    </xsl:template>

    <!-- Bookmark titles are PDF strings and never use the renderer's font map. -->
    <xsl:template match="text()[not(ancestor::fo:bookmark-title)][matches(., '[&#x10000;-&#x10FFFF;]')]">
        <xsl:variable name="han" select="exists(ancestor::fo:inline[@font-family = 'TLS Han B'])"/>
        <xsl:analyze-string select="." regex="[&#x10000;-&#x10FFFF;]">
            <xsl:matching-substring>
                <xsl:choose>
                    <xsl:when test="$han and contains($retained, .)">
                        <xsl:value-of select="."/>
                    </xsl:when>
                    <xsl:otherwise>
                        <fo:inline font-family="TLS Latin">
                            <xsl:value-of select="concat('[U+', pdf:hex(string-to-codepoints(.)), ']')"/>
                        </fo:inline>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:matching-substring>
            <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
        </xsl:analyze-string>
    </xsl:template>

    <xsl:template match="fo:page-sequence[1]/fo:flow/fo:block[fo:basic-link]">
        <xsl:next-match/>
        <fo:block font-size="9pt" color="#46564a" space-after="8pt">
            Some supplementary characters are shown as [U+…] code points.
        </fo:block>
    </xsl:template>
</xsl:stylesheet>
