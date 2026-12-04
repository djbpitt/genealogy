<?xml version="1.0" encoding="UTF-8"?>
<schema xmlns="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt3">
    <let name="genealogyXML" value="doc('../genealogy.xml')"/>

    <pattern>
        <rule context="fn" xml:space="preserve">
  <let name="nextNode" value="following-sibling::node()[1]"/>
  <let name="allowedStarts" value="(' ', '.', ',', ']', ')', ';', '’', '&#x0a;')"/>
  <assert test="
                    not($nextNode) or
                    ($nextNode instance of text() and
                    (some $ch in $allowedStarts
                        satisfies starts-with($nextNode, $ch)))">
A footnote (&lt;fn&gt;) must either be at the end of its parent or be immediately followed by a text node starting with a space, newline, or allowed punctuation character.
  </assert>
</rule>
    </pattern>

    <pattern>
        <rule context="link" xml:space="preserve">
            <let name="pointer" value="@target"/>
            <assert test="$genealogyXML//person[@xml:id eq $pointer]">
                @target must point to a valid person in the genealogy project.
            </assert>
        </rule>
    </pattern>
</schema>
