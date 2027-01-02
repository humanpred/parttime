# parttime

## Changes to highlight

* **Maintainer.** The maintainer changes from Doug Kelkhoff
  (doug.kelkhoff@gmail.com) to Bill Denney (wdenney@humanpredictions.com). Doug
  Kelkhoff remains an author.
* **License.** The license changes from "MIT + file LICENSE" to "GPL (>= 3)".
* **Repository.** The `URL` and `BugReports` fields now point to
  <https://github.com/humanpred/parttime>.

## Expected NOTE

    Found the following (possibly) invalid URLs:
      URL: https://www.cdisc.org/system/files/members/standard/foundational/SDTMIG_v3.4.pdf
        From: man/parse_parttime.Rd
        Status: 403
        Message: Forbidden

This is the specification of the date-time format that `parse_cdisc_datetime()`
reads. CDISC serves it only to signed-in users, so an automated check is
refused.
