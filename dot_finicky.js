// ~/.finicky.js
export default {
  defaultBrowser: "Vivaldi",
  //defaultBrowser: "Google Chrome",
  /*
  rewrite: [
    {
      // Redirect all x.com urls to use xcancel.com
      match: "x.com/*",
      url: (url) => {
        url.host = "xcancel.com";
        return url;
      },
    },
  ],
  */
  handlers: [
    {
      // Open all bsky.app urls in Firefox
      match: "bsky.app/*",
      browser: "Vivladi",
    },
    {
      // Open google.com and *.google.com urls in Google Chrome
      match: [
        "google.com/*", // match google.com urls
        "*.google.com*", // also match google.com subdomains
        "*.atlassian.net/*",
        "github.com/snyk/*",
	"github.com/snyk-*",
        "app.snyk.io/*",
        "snyk.interactgo.com/*",
        "*.workday.com/*",
        "*.myworkday.com/*",
        "*.looker.com/*",
        "snyksec.lightning.force.com/*",
	"https://evo.dev.snyk.io/",
	"evo.*",
        "file://*",
	"https://app.amplitude.com/analytics/snyk/*",
	"https://snyk.highspot.com/*",
	"https://claude.ai/*",
	"https://*.claude.ai/*",
	"https://auth.openai.com/*",
	"https://github.com/enterprises/snyk/*",
	"https://snykhome.snyk.io/*",
	"https://snyk.aha.io/*",
	"https://app.vanta.com/",
	"https://*.teleport.sh/",
	"https://*.snyk-int*",
        "https://*.okta.com/*",
 	"https://snyk.enterprise.slack.com/*",
	"https://app.espresa.com/*",
	"https://snyk.slack.com/*",
	"https://*.cursor.com/*",
	"https://cursor.com/*",
	"https://*.workos.com/*",
      ],
      browser: {
        name: "Google Chrome",
        //args: ["--new-window"]
      }
    },
  ],
};
