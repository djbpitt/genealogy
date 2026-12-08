<?xml version="1.0" encoding="UTF-8"?>
<schema xmlns="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt2">
    <let name="genealogyXML" value="doc('genealogy.xml')"/>
    <pattern>
        <rule context="person">
            <let name="pointer" value="@xml:id"/>
            <report
                test="$genealogyXML//marriage/children/child[@pointer = $pointer] and (not(parents) or not(parents/father) or not(parents/mother))"
                >This person is listed as a child, but does not have his/her parents
                listed.</report>
        </rule>
        <rule context="firstName">
            <report test=". eq 'N.N.'">Unknown names are spelled "N. N." (with a space in the
                middle); this example has no space</report>
        </rule>
        <rule context="person/note">
            <assert test="doc-available(concat('notes/', @link))">This note points to a file that
                does not exist in the ./notes/ directory or is not a (valid) XML file.</assert>
        </rule>
        <rule context="date">
            <report test=". ne normalize-space(.)">Leading and trailing spaces are not allowed on
                &lt;date&gt; elements</report>
        </rule>
    </pattern>
    <pattern>
        <rule context="name/*">
            <report test="not(self::source) and empty(.)">Children of &lt;name&gt; cannot be
                empty</report>
            <report test="not(self::source) and normalize-space(.) ne .">Children of &lt;name&gt;
                must be whitespace normalized: no leading, trailing, or consecutive space
                characters</report>
        </rule>
    </pattern>
</schema>
