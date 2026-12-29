#!/usr/bin/env perl -w

$hwex = $ARGV[0];
$hw = $ARGV[1];

$fentry = "entry.xml";
$jibiki = "https://jibiki.fr/jibiki/api/Cesselin/jpn";

BEGIN {undef $/;}

$handle = `curl "$jibiki/cdm-headword/$hwex/handle/?strategy=EQUAL"`;
$handle =~ s/^.*<d:handle>([^<]+)<\/d:handle>.*$/$1/sm;
$fex = `curl "$jibiki/handle/$handle"`;
$fex =~ s/\n//g;
$fex =~ s/>\s+/>/g;
$fex =~ /<d:contribution d:contribid="([^"]+)"/;
$contribid = $1;
$fex =~ s/^.*<article /<article /;
$fex =~ s/<\/article>.*/<\/article>/;

$roma = "";
if ($fex =~ /<vedette-romaji affiche="([^\"+])"/) {
    $roma = $1;
}
else {
    $fex =~ /<vedette-romaji[^>]+>([^<]+)</;
    $roma = $1;
}
$roma = lc($roma);
$romajidx = $roma;
$romajidx =~ s/ //g;
$fex =~ /<vedette-hiragana>([^<]+)</;
$hira = $1;
$fex =~ /<vedette-jpn[^>]+>([^<]+)</;
$jpn = $1;

$domaine = "";
if ($fex =~ /<étiquettes><domaine>([^<]+)</) {
    $domaine = "<domaine>".$1."</domaine>";
}
else {
    $domaine = "<domaine/>";
}
$gram = "";
if ($fex =~ /<gram>([^<]+)</) {
    $gram = "<gram>$1</gram>";
}
else {
    $gram = "<gram/>";
}

$fex =~ /<texte-sens>(.*)?<\/texte-sens>/;
$textesens = $1;
$fex =~ s/^.*<exemples>//;
$fex =~ s/^.*<exemples\/>/<\/exemples>/;
$fex = "<exemple><romaji>$roma</romaji><romajidx>$romajidx</romajidx><hiragana>$hira</hiragana><kanji>$jpn</kanji><jpn>$jpn</jpn><français><sous-bloc-gram><étiquettes-français>$domaine$gram</étiquettes-français><sous-sens><étiquettes-sous-sens><domaine/><gram/></étiquettes-sous-sens><texte-sous-sens>$textesens</texte-sous-sens></sous-sens></sous-bloc-gram></français></exemple>".$fex;
# print $fex;

$handle = `curl "$jibiki/cdm-headword/$hw/handle/?strategy=EQUAL"`;
$handle =~ s/^.*<d:handle>([^<]+)<\/d:handle>.*$/$1/sm;
$entry = `curl "$jibiki/handle/$handle"`;
$entry =~ s/\n//g;
$entry =~ s/>\s+/>/g;
$entry =~ s/^.*<article /<article /sm;
$entry =~ s/<\/exemples>.*//sm;
$entry =~ /<article id="([^"]+)"/;
$entryid = $1;

print $entry,$fex,"\n";

`echo '$entry$fex' > $fentry`;

print "./put.sh ".$entryid,"\n","./delete.sh ".$contribid,"\n";