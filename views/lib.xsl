<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math" exclude-result-prefixes="xs math"
    version="3.0">
    <xsl:template match="name">
        <a href="{concat('person?target=',../@xml:id)}">
            <xsl:apply-templates/>
            <xsl:if test="not(../@origin = ('Rus''', 'unknown'))">
                <!-- Render "of [place] only if known and non-Rusian -->
                <xsl:value-of select="concat(' of ', ../@origin)"/>
            </xsl:if>
        </a>
    </xsl:template>
</xsl:stylesheet>
