#!/usr/bin/env ruby
#    RubyRipperRemix - A secure ripper for Linux/BSD/OSX
#    Copyright (C) 2026  Masterisk-F
#
#    This file is part of RubyRipperRemix. RubyRipperRemix is free software: you can
#    redistribute it and/or modify it under the terms of the GNU General
#    Public License as published by the Free Software Foundation, either
#    version 3 of the License, or (at your option) any later version.
#
#    This program is distributed in the hope that it will be useful,
#    but WITHOUT ANY WARRANTY; without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#    GNU General Public License for more details.
#
#    You should have received a copy of the GNU General Public License
#    along with this program.  If not, see <http://www.gnu.org/licenses/>

require 'rubyripper/cli/cliPreferences'

describe CliPreferences do
  let(:options) { {'file' => '/nonexistent/config', 'testdisc' => false, 'configure' => false, 'defaults' => false} }
  let(:arguments) { double('CliArguments', :options => options) }
  let(:out) { StringIO.new }
  let(:int) { double('CliGetInt').as_null_object }
  let(:bool) { double('CliGetBool').as_null_object }
  let(:string) { double('CliGetString').as_null_object }
  let(:prefs) { double('Preferences::Main', :filename => '/default/config').as_null_object }

  let(:cli_prefs) { CliPreferences.new(arguments, out, int, bool, string, prefs) }

  context "When the provided config file does not exist" do
    it "should pass both warning lines through gettext" do
      allow(cli_prefs).to receive(:_) {|text| "TR: #{text}"}
      cli_prefs.read
      expect(out.string).to include("TR: WARNING: the provided configfile is not found.\n")
      expect(out.string).to include("TR: The default preferences are used instead.\n")
    end
  end

  context "When displaying preference menus" do
    [
      :showMainMenu,
      :showSubMenuRipping,
      :showSubMenuToc,
      :showSubMenuCodecs,
      :showSubMenuMetadata,
      :showSubMenuOther
    ].each do |menu_method|
      it "should pass the prompt string through gettext in #{menu_method}" do
        allow(cli_prefs).to receive(:_) {|text| "TR: #{text}"}
        allow(cli_prefs).to receive(:showBool).and_return('[*]')
        expect(int).to receive(:get).with("TR: Please type the number of the setting you wish to change", 99)
        cli_prefs.send(menu_method)
      end
    end
  end
end
