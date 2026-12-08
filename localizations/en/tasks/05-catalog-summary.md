# Main task: Catalog summary

Source: <https://github.com/github-samples/tailspin-toys/blob/9cd9a450f923c7a084bd47d661877d82ff710826/.github/bootstrap-issues/05-catalog-summary.md>

Pinned SHA: `9cd9a450f923c7a084bd47d661877d82ff710826`

Paste the original text section below after the common prompt, without translating or summarizing it. The workshop doesn't create GitHub issues. The original text is only a set of requirements, so judge whether the implementation is correct from the results of the tests that you run in each lab.

<!-- BEGIN ORIGINAL -->
# Show a catalog summary on the home page

The home page jumps straight into the featured games grid without giving visitors a sense of the catalog's size or quality. Adding a small summary — such as the total number of games and the average star rating — gives backers useful at-a-glance context and makes the landing page feel more alive. This builds entirely on data already available in the data layer.

## Acceptance criteria

- [ ] The home page displays the total number of games in the catalog
- [ ] The home page displays the average star rating across games that have a rating
- [ ] The summary handles edge cases gracefully (no games, or no rated games)
- [ ] The summary follows the project's styling and accessibility guidelines and includes `data-testid` attributes
- [ ] A data-access helper computes the summary deterministically, with unit test coverage, and Playwright e2e tests verify it renders on the home page
<!-- END ORIGINAL -->

## Original license notice

The original [LICENSE](https://github.com/github-samples/tailspin-toys/blob/9cd9a450f923c7a084bd47d661877d82ff710826/LICENSE) is kept unchanged.

```text
MIT License

Copyright GitHub, Inc.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
