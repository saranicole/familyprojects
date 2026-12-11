#!/usr/bin/env bash
# Downloads the photos and forms from the old WordPress site into static/.
# Run this ONCE, before Bluehost is cancelled:  bash scripts/fetch-media.sh
set -u
cd "$(dirname "$0")/.."
OLD="https://jerristreeter.com/wp-content/uploads"
mkdir -p static/images static/forms
ok=0; fail=0
get() { # get <remote path> <local file>
  if [ -s "$2" ]; then echo "have  $2"; ok=$((ok+1)); return; fi
  if curl -fsSL --retry 2 -o "$2.tmp" "$OLD/$1"; then mv "$2.tmp" "$2"; echo "got   $2"; ok=$((ok+1));
  else rm -f "$2.tmp"; echo "MISS  $OLD/$1"; fail=$((fail+1)); fi
}
get 2021/02/IMG00073-20090822-1200.jpg                         static/images/back-field.jpg
get 2021/02/IMG00009-20100606-1541.jpg                         static/images/stu-bentley-jerri.jpg
get 2010/06/IMG00012-20100717-16421.jpg                        static/images/snack-time.jpg
get 2010/08/biking1.jpg                                        static/images/bike-walk-penelope.jpg
get 2010/08/pennyforest2.jpg                                   static/images/forest-walk.jpg
get 2010/08/cyfrekl.jpg                                        static/images/chasing-ball.jpg
get 2010/08/bstu.jpg                                           static/images/bentley-stuart.jpg
get 2011/03/zigs.jpg                                           static/images/ziggy.jpg
get 2011/03/20140115_104916.jpg                                static/images/happy-guest.jpg
get 2011/03/IMG00103-20100905-13091.jpg                        static/images/peter-mary-pup.jpg
get 2021/02/50899035_10156264565473175_4635288422792036352_o.jpg static/images/snuggling.jpg
get 2021/02/13698215_10153852095088175_7964875312503748183_o.jpg static/images/snowplay.jpg
get 2021/01/luluforte.jpg                                      static/images/lulu.jpg
get 2020/12/dogs.jpg                                           static/images/dogs.jpg
get 2009/03/paws.jpg                                           static/images/paws.jpg
get 2010/06/WaiverHS.pdf                                       static/forms/waiver.pdf
get 2010/06/PetBrdgForm.pdf                                    static/forms/pet-boarding-agreement.pdf
get "2010/06/Client-Information-SheetRev..pdf"                 static/forms/client-information-sheet.pdf
[ -s static/forms/client-information-sheet.pdf ] || get 2021/02/Client-Information-Sheet.pdf static/forms/client-information-sheet.pdf
get 2010/08/CB4-Aforms1.pdf                                    static/forms/club-baron-forms.pdf
get 2021/02/directions.pdf                                     static/forms/directions.pdf
echo; echo "$ok downloaded or present, $fail missing."
[ "$fail" -eq 0 ] || echo "Missing files show a paw placeholder on the site. Copy them from a Bluehost backup (File Manager > public_html/wp-content/uploads) if needed."
