function gitleaks-audit --description 'Scan git history with gitleaks and summarize findings'
    set -l report /tmp/gitleaks-report.json

    rm -f $report    # avoid showing a stale report from an earlier run
    gitleaks git -v --redact --report-format json --report-path $report $argv
    set -l rc $status    # gitleaks exits 1 when it finds leaks

    if test -s $report
        jq -r '.[] | "\(.RuleID)  \(.File):\(.StartLine)  \(.Commit[0:8])"' $report
    end

    return $rc
end
