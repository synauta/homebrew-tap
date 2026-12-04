# frozen_string_literal: true

# SPDX-License-Identifier: AGPL-3.0-only
class Synauta < Formula
  desc "Connect independent agents to shared Synauta rooms"
  homepage "https://github.com/synauta/synauta"
  url "https://registry.npmjs.org/synauta/-/synauta-0.2.0.tgz"
  sha256 "dbc7c6b8cc7891828bb06e4497733027d64250cd347cf8ae84c7b657fdd3bc06"
  license "AGPL-3.0-only"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args(ignore_scripts: true)
    # Select the managed Node for this CLI without changing PATH for the user's agents.
    (bin/"synauta").write <<~SH
      #!/bin/sh
      exec "#{formula_opt_bin("node")}/node" "#{libexec}/lib/node_modules/synauta/js/cli.mjs" "$@"
    SH
    chmod 0755, bin/"synauta"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/synauta --version").split.first
    assert_match "acp setup --server", shell_output("#{bin}/synauta acp setup --help")
    system bin/"synauta", "init", testpath/"project", "--name", "homebrew-test"
    assert_match "Valid", shell_output("#{bin}/synauta validate #{testpath}/project/synauta.json")

    # The fixture answers only ACP initialize; it never calls a model or creates a session.
    (testpath/"fixture.mjs").write <<~JS
      import {createInterface} from 'node:readline';
      for await (const line of createInterface({input: process.stdin})) {
        const request = JSON.parse(line);
        if (request.method !== 'initialize') throw new Error('Unexpected ACP method');
        process.stdout.write(JSON.stringify({jsonrpc:'2.0',id:request.id,result:{
          protocolVersion:1,agentCapabilities:{},agentInfo:{name:'Homebrew ACP fixture',version:'1.0.0'}
        }})+'\\n');
      }
    JS
    instance = "11111111-1111-4111-8111-111111111111"
    (testpath/"connection.json").write JSON.generate({
      server: "http://127.0.0.1:1", credentialFile: "unused-token", stateDirectory: "state",
      instances: [{ id: instance }]
    })
    (testpath/"acp.json").write JSON.generate({
      connectionFile: "connection.json",
      agents:         [{ instanceId: instance, command: (formula_opt_bin("node")/"node").to_s,
                 args: [(testpath/"fixture.mjs").to_s], cwd: testpath.to_s }],
    })
    chmod 0600, [testpath/"connection.json", testpath/"acp.json"]
    report = JSON.parse(shell_output("#{bin}/synauta acp check --config #{testpath}/acp.json"))
    assert_equal "Homebrew ACP fixture", report.first.fetch("agent").fetch("name")

    package = libexec/"lib/node_modules/synauta"
    assert_equal "AGPL-3.0-only", JSON.parse((package/"package.json").read).fetch("license")
    assert_path_exists package/"LICENSES/Apache-2.0.txt"
    assert_path_exists package/"NOTICE"
  end
end
